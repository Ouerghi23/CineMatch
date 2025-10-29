//
//  User.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import FirebaseFirestore

// MARK: - User Model
struct User: Identifiable, Codable {
    @DocumentID var id: String?
    var email: String
    var displayName: String
    var photoURL: String?
    var favoriteGenres: [Int]
    var watchlist: [Int] // IDs des films
    var watched: [Int] // Films déjà vus
    var createdAt: Date
    var bio: String?
    
    enum CodingKeys: String, CodingKey {
        case id, email, displayName, photoURL
        case favoriteGenres, watchlist, watched
        case createdAt, bio
    }
    
    // Initializer par défaut
    init(id: String? = nil,
         email: String,
         displayName: String,
         photoURL: String? = nil,
         favoriteGenres: [Int] = [],
         watchlist: [Int] = [],
         watched: [Int] = [],
         createdAt: Date = Date(),
         bio: String? = nil) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.photoURL = photoURL
        self.favoriteGenres = favoriteGenres
        self.watchlist = watchlist
        self.watched = watched
        self.createdAt = createdAt
        self.bio = bio
    }
    
    // Stats utilisateur
    var watchedCount: Int {
        watched.count
    }
    
    var watchlistCount: Int {
        watchlist.count
    }
}

// MARK: - Movie List (Liste personnalisée)
struct MovieList: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var description: String?
    var movieIds: [Int]
    var createdBy: String // User ID
    var isPublic: Bool
    var sharedWith: [String] // User IDs
    var createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, movieIds
        case createdBy, isPublic, sharedWith
        case createdAt, updatedAt
    }
}
