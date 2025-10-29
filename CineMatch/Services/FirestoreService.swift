//
//  FirestoreService.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import FirebaseFirestore

// MARK: - Firestore Service
class FirestoreService {
    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Movie Lists
    
    // Créer une liste
    func createList(name: String, description: String?, isPublic: Bool, userId: String) async throws -> MovieList {
        let list = MovieList(
            name: name,
            description: description,
            movieIds: [],
            createdBy: userId,
            isPublic: isPublic,
            sharedWith: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        
        let docRef = try db.collection("lists").addDocument(from: list)
        var createdList = list
        createdList.id = docRef.documentID
        
        return createdList
    }
    
    // Récupérer les listes d'un utilisateur
    func fetchUserLists(userId: String) async throws -> [MovieList] {
        let snapshot = try await db.collection("lists")
            .whereField("createdBy", isEqualTo: userId)
            .order(by: "updatedAt", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: MovieList.self) }
    }
    
    // Récupérer les listes partagées avec l'utilisateur
    func fetchSharedLists(userId: String) async throws -> [MovieList] {
        let snapshot = try await db.collection("lists")
            .whereField("sharedWith", arrayContains: userId)
            .order(by: "updatedAt", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: MovieList.self) }
    }
    
    // Ajouter un film à une liste
    func addMovieToList(listId: String, movieId: Int) async throws {
        try await db.collection("lists").document(listId).updateData([
            "movieIds": FieldValue.arrayUnion([movieId]),
            "updatedAt": Date()
        ])
    }
    
    // Retirer un film d'une liste
    func removeMovieFromList(listId: String, movieId: Int) async throws {
        try await db.collection("lists").document(listId).updateData([
            "movieIds": FieldValue.arrayRemove([movieId]),
            "updatedAt": Date()
        ])
    }
    
    // Supprimer une liste
    func deleteList(listId: String) async throws {
        try await db.collection("lists").document(listId).delete()
    }
    
    // Partager une liste avec un utilisateur
    func shareList(listId: String, withUserId: String) async throws {
        try await db.collection("lists").document(listId).updateData([
            "sharedWith": FieldValue.arrayUnion([withUserId]),
            "updatedAt": Date()
        ])
    }
}
