//
//  TMDBService.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation

// MARK: - TMDB Service
class TMDBService {
    static let shared = TMDBService()
    private init() {}
    
    // MARK: - Fetch Popular Movies
    func fetchPopularMovies(page: Int = 1) async throws -> [Movie] {
        let endpoint = TMDBEndpoint.popular(page: page)
        let response: TMDBResponse = try await request(endpoint: endpoint)
        return response.results
    }
    
    // MARK: - Fetch Trending Movies
    func fetchTrendingMovies(timeWindow: String = "week") async throws -> [Movie] {
        let endpoint = TMDBEndpoint.trending(timeWindow: timeWindow)
        let response: TMDBResponse = try await request(endpoint: endpoint)
        return response.results
    }
    
    // MARK: - Search Movies
    func searchMovies(query: String, page: Int = 1) async throws -> [Movie] {
        guard !query.isEmpty else { return [] }
        let endpoint = TMDBEndpoint.search(query: query, page: page)
        let response: TMDBResponse = try await request(endpoint: endpoint)
        return response.results
    }
    
    // MARK: - Fetch Movie Details
    func fetchMovieDetail(id: Int) async throws -> MovieDetail {
        let endpoint = TMDBEndpoint.movieDetail(id: id)
        return try await request(endpoint: endpoint)
    }
    
    // MARK: - Discover Movies by Genre
    func discoverMovies(genreId: Int? = nil, page: Int = 1) async throws -> [Movie] {
        let endpoint = TMDBEndpoint.discover(genreId: genreId, page: page)
        let response: TMDBResponse = try await request(endpoint: endpoint)
        return response.results
    }
    
    // MARK: - Generic Request Method
    private func request<T: Decodable>(endpoint: TMDBEndpoint) async throws -> T {
        var components = URLComponents(string: APIConstants.tmdbBaseURL + endpoint.path)
        components?.queryItems = endpoint.queryItems
        
        guard let url = components?.url else {
            throw TMDBError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw TMDBError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw TMDBError.serverError(statusCode: httpResponse.statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw TMDBError.decodingError
        }
    }
}

// MARK: - TMDB Errors
enum TMDBError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .invalidResponse:
            return "Réponse invalide du serveur"
        case .serverError(let statusCode):
            return "Erreur serveur (Code: \(statusCode))"
        case .decodingError:
            return "Erreur lors du décodage des données"
        case .networkError:
            return "Erreur de connexion réseau"
        }
    }
}
