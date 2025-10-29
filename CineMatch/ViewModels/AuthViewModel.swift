//
//  AuthViewModel.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import SwiftUI

// MARK: - Auth ViewModel
@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var displayName = ""
    @Published var confirmPassword = ""
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var shakeEffect = false
    
    private let authService = AuthService.shared
    
    // MARK: - Validation
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    var isValidPassword: Bool {
        password.count >= 6
    }
    
    var passwordsMatch: Bool {
        password == confirmPassword
    }
    
    var canSignIn: Bool {
        isValidEmail && isValidPassword
    }
    
    var canSignUp: Bool {
        isValidEmail && isValidPassword && passwordsMatch && !displayName.isEmpty
    }
    
    // MARK: - Sign In
    func signIn() async {
        guard canSignIn else {
            showErrorMessage("Veuillez vérifier vos identifiants")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.signIn(email: email, password: password)
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Up
    func signUp() async {
        guard canSignUp else {
            if displayName.isEmpty {
                showErrorMessage("Veuillez entrer votre nom")
            } else if !passwordsMatch {
                showErrorMessage("Les mots de passe ne correspondent pas")
            } else {
                showErrorMessage("Veuillez vérifier vos informations")
            }
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.signUp(
                email: email,
                password: password,
                displayName: displayName
            )
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Reset Password
    func resetPassword() async {
        guard isValidEmail else {
            showErrorMessage("Veuillez entrer un email valide")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.resetPassword(email: email)
            showErrorMessage("Email de réinitialisation envoyé !", isError: false)
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    // MARK: - Helper
    private func showErrorMessage(_ message: String, isError: Bool = true) {
        errorMessage = message
        showError = true
        
        if isError {
            shakeEffect = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.shakeEffect = false
            }
        }
        
        // Auto-dismiss après 3 secondes
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.showError = false
        }
    }
    
    func clearFields() {
        email = ""
        password = ""
        displayName = ""
        confirmPassword = ""
        errorMessage = nil
        showError = false
    }
}
