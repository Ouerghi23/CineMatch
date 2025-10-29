//
//  SignUpView.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name, email, password, confirm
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
                        
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                        Text("Inscription")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Créez votre compte")
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.bottom, 20)
                    
                    // Form
                    VStack(spacing: 20) {
                        CustomTextField(
                            placeholder: "Nom complet",
                            text: $viewModel.displayName,
                            icon: "person.fill"
                        )
                        .focused($focusedField, equals: .name)
                        .shake(viewModel.shakeEffect)
                        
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
                            placeholder: "Mot de passe (min. 6 caractères)",
                            text: $viewModel.password,
                            isSecure: true,
                            icon: "lock.fill"
                        )
                        .focused($focusedField, equals: .password)
                        .shake(viewModel.shakeEffect)
                        
                        CustomTextField(
                            placeholder: "Confirmer le mot de passe",
                            text: $viewModel.confirmPassword,
                            isSecure: true,
                            icon: "lock.fill"
                        )
                        .focused($focusedField, equals: .confirm)
                        .shake(viewModel.shakeEffect)
                        
                        // Password strength indicator
                        if !viewModel.password.isEmpty {
                            HStack(spacing: 5) {
                                ForEach(0..<3) { index in
                                    Rectangle()
                                        .fill(passwordStrengthColor(index))
                                        .frame(height: 4)
                                        .cornerRadius(2)
                                }
                            }
                            .padding(.horizontal, 5)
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
                    
                    // Bouton d'inscription
                    CustomButton(
                        title: "Créer mon compte",
                        action: {
                            focusedField = nil
                            Task {
                                await viewModel.signUp()
                            }
                        },
                        isLoading: viewModel.isLoading,
                        backgroundColor: .blue
                    )
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                    .disabled(!viewModel.canSignUp)
                    .opacity(viewModel.canSignUp ? 1 : 0.6)
                    
                    Spacer()
                }
                .padding(.top, 40)
            }
            .onTapGesture {
                focusedField = nil
            }
        }
    }
    
    private func passwordStrengthColor(_ index: Int) -> Color {
        let strength = passwordStrength()
        if index < strength {
            switch strength {
            case 1: return .red
            case 2: return .orange
            case 3: return .green
            default: return .gray.opacity(0.3)
            }
        }
        return .gray.opacity(0.3)
    }
    
    private func passwordStrength() -> Int {
        let password = viewModel.password
        if password.count < 6 { return 0 }
        if password.count < 8 { return 1 }
        if password.count < 12 { return 2 }
        return 3
    }
}

#Preview {
    SignUpView()
}
