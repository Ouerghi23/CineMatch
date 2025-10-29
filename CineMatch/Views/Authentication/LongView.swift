//
//  LongView.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct LoginView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @State private var showResetPassword = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 10) {
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "xmark")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Circle())
                            }
                            Spacer()
                        }
                        
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        Text("Connexion")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Bon retour parmi nous !")
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.bottom, 20)
                    
                    // Form
                    VStack(spacing: 20) {
                        CustomTextField(
                            placeholder: "Email",
                            text: $viewModel.email,
                            icon: "envelope.fill"
                        )
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .focused($focusedField, equals: .email)
                        .shake(viewModel.shakeEffect)
                        
                        CustomTextField(
                            placeholder: "Mot de passe",
                            text: $viewModel.password,
                            isSecure: true,
                            icon: "lock.fill"
                        )
                        .focused($focusedField, equals: .password)
                        .shake(viewModel.shakeEffect)
                        
                        // Mot de passe oublié
                        HStack {
                            Spacer()
                            Button("Mot de passe oublié ?") {
                                showResetPassword = true
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    // Error message
                    if viewModel.showError, let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(error)
                                .font(.subheadline)
                        }
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    // Bouton de connexion
                    CustomButton(
                        title: "Se connecter",
                        action: {
                            focusedField = nil
                            Task {
                                await viewModel.signIn()
                            }
                        },
                        isLoading: viewModel.isLoading,
                        backgroundColor: .purple
                    )
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                    .disabled(!viewModel.canSignIn)
                    .opacity(viewModel.canSignIn ? 1 : 0.6)
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .onTapGesture {
                focusedField = nil
            }
        }
        .alert("Réinitialiser le mot de passe", isPresented: $showResetPassword) {
            TextField("Email", text: $viewModel.email)
            Button("Annuler", role: .cancel) { }
            Button("Envoyer") {
                Task {
                    await viewModel.resetPassword()
                }
            }
        } message: {
            Text("Entrez votre email pour recevoir un lien de réinitialisation")
        }
    }
}

#Preview {
    LoginView()
}
