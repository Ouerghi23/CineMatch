//
//  Constants.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import SwiftUI

// MARK: - API Constants
struct APIConstants {
    // Vous devrez créer un compte gratuit sur https://www.themoviedb.org/settings/api
    // et remplacer cette clé par la vôtre
    static let tmdbAPIKey = "907d6f7f2f1cddde897230fd75accbcf"
    static let tmdbBaseURL = "https://api.themoviedb.org/3"
    static let tmdbImageBaseURL = "https://image.tmdb.org/t/p/"
}

// MARK: - API Endpoints
enum TMDBEndpoint {
    case popular(page: Int)
    case trending(timeWindow: String)
    case search(query: String, page: Int)
    case movieDetail(id: Int)
    case discover(genreId: Int?, page: Int)
    
    var path: String {
        switch self {
        case .popular:
            return "/movie/popular"
        case .trending(let timeWindow):
            return "/trending/movie/\(timeWindow)"
        case .search:
            return "/search/movie"
        case .movieDetail(let id):
            return "/movie/\(id)"
        case .discover:
            return "/discover/movie"
        }
    }
    
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "api_key", value: APIConstants.tmdbAPIKey)]
        
        switch self {
        case .popular(let page), .search(_, let page), .discover(_, let page):
            items.append(URLQueryItem(name: "page", value: "\(page)"))
            
        case .search(let query, _):
            items.append(URLQueryItem(name: "query", value: query))
            
        case .discover(let genreId, _):
            if let genreId = genreId {
                items.append(URLQueryItem(name: "with_genres", value: "\(genreId)"))
            }
            items.append(URLQueryItem(name: "sort_by", value: "popularity.desc"))
            
        default:
            break
        }
        
        return items
    }
}

// MARK: - Genres Dictionary
struct Genres {
    static let dictionary: [Int: String] = [
        28: "Action",
        12: "Aventure",
        16: "Animation",
        35: "Comédie",
        80: "Crime",
        99: "Documentaire",
        18: "Drame",
        10751: "Familial",
        14: "Fantastique",
        36: "Histoire",
        27: "Horreur",
        10402: "Musique",
        9648: "Mystère",
        10749: "Romance",
        878: "Science-Fiction",
        10770: "Téléfilm",
        53: "Thriller",
        10752: "Guerre",
        37: "Western"
    ]
    
    static func name(for id: Int) -> String {
        dictionary[id] ?? "Inconnu"
    }
}

// MARK: - Color Theme
extension Color {
    static let primaryColor = Color("PrimaryColor")
    static let secondaryColor = Color("SecondaryColor")
    static let backgroundColor = Color("BackgroundColor")
    static let cardBackground = Color("CardBackground")
    
    // Fallback si les couleurs ne sont pas définies dans Assets
    static let appPrimary = Color(red: 0.9, green: 0.2, blue: 0.3)
    static let appSecondary = Color(red: 0.1, green: 0.1, blue: 0.15)
}
