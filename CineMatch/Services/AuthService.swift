//
//  AuthService.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - Auth Service
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    private init() {
        checkAuthStatus()
    }
    
    // MARK: - Check Auth Status
    func checkAuthStatus() {
        if let firebaseUser = auth.currentUser {
            Task {
                await fetchUserData(uid: firebaseUser.uid)
            }
        }
    }
    
    // MARK: - Sign Up
    func signUp(email: String, password: String, displayName: String) async throws {
        let result = try await auth.createUser(withEmail: email, password: password)
        
        // Créer le profil utilisateur dans Firestore
        let newUser = User(
            id: result.user.uid,
            email: email,
            displayName: displayName
        )
        
        try await saveUserToFirestore(user: newUser)
        
        await MainActor.run {
            self.currentUser = newUser
            self.isAuthenticated = true
        }
    }
    
    // MARK: - Sign In
    func signIn(email: String, password: String) async throws {
        let result = try await auth.signIn(withEmail: email, password: password)
        await fetchUserData(uid: result.user.uid)
    }
    
    // MARK: - Sign Out
    func signOut() throws {
        try auth.signOut()
        
        DispatchQueue.main.async {
            self.currentUser = nil
            self.isAuthenticated = false
        }
    }
    
    // MARK: - Fetch User Data
    private func fetchUserData(uid: String) async {
        do {
            let document = try await db.collection("users").document(uid).getDocument()
            
            if let user = try? document.data(as: User.self) {
                await MainActor.run {
                    self.currentUser = user
                    self.isAuthenticated = true
                }
            }
        } catch {
            print("Error fetching user: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Save User to Firestore
    private func saveUserToFirestore(user: User) async throws {
        guard let uid = user.id else { return }
        try db.collection("users").document(uid).setData(from: user)
    }
    
    // MARK: - Update User Profile
    func updateUserProfile(displayName: String? = nil, bio: String? = nil, photoURL: String? = nil) async throws {
        guard let currentUser = currentUser, let uid = currentUser.id else {
            throw AuthError.noUser
        }
        
        var updatedUser = currentUser
        
        if let displayName = displayName {
            updatedUser.displayName = displayName
        }
        if let bio = bio {
            updatedUser.bio = bio
        }
        if let photoURL = photoURL {
            updatedUser.photoURL = photoURL
        }
        
        try await db.collection("users").document(uid).setData(from: updatedUser)
        
        await MainActor.run {
            self.currentUser = updatedUser
        }
    }
    
    // MARK: - Add to Watchlist
    func addToWatchlist(movieId: Int) async throws {
        guard let currentUser = currentUser, let uid = currentUser.id else {
            throw AuthError.noUser
        }
        
        var updatedUser = currentUser
        if !updatedUser.watchlist.contains(movieId) {
            updatedUser.watchlist.append(movieId)
        }
        
        try await db.collection("users").document(uid).updateData([
            "watchlist": updatedUser.watchlist
        ])
        
        await MainActor.run {
            self.currentUser = updatedUser
        }
    }
    
    // MARK: - Add to Watched
    func addToWatched(movieId: Int) async throws {
        guard let currentUser = currentUser, let uid = currentUser.id else {
            throw AuthError.noUser
        }
        
        var updatedUser = currentUser
        if !updatedUser.watched.contains(movieId) {
            updatedUser.watched.append(movieId)
        }
        
        // Retirer de la watchlist si présent
        updatedUser.watchlist.removeAll { $0 == movieId }
        
        try await db.collection("users").document(uid).updateData([
            "watched": updatedUser.watched,
            "watchlist": updatedUser.watchlist
        ])
        
        await MainActor.run {
            self.currentUser = updatedUser
        }
    }
    
    // MARK: - Reset Password
    func resetPassword(email: String) async throws {
        try await auth.sendPasswordReset(withEmail: email)
    }
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case noUser
    case invalidCredentials
    case userNotFound
    
    var errorDescription: String? {
        switch self {
        case .noUser:
            return "Aucun utilisateur connecté"
        case .invalidCredentials:
            return "Identifiants invalides"
        case .userNotFound:
            return "Utilisateur non trouvé"
        }
    }
}
