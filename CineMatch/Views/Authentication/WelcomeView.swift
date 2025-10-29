//
//  WelcomeView.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI


struct WelcomeView: View {
    @State private var showLogin = false
    @State private var showSignUp = false
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var buttonsOffset: CGFloat = 100
    
    var body: some View {
        ZStack {
            // Background animé
            AnimatedBackground()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Logo et titre
                VStack(spacing: 20) {
                    Image(systemName: "film.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        .glow(color: .purple, radius: 20)
                    
                    Text("CineMatch")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(logoOpacity)
                    
                    Text("Découvrez, partagez, votez")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))
                        .opacity(logoOpacity)
                }
                
                Spacer()
                
                // Boutons
                VStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.spring()) {
                            showLogin = true
                        }
                    }) {
                        Text("Se connecter")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.purple, .blue]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            showSignUp = true
                        }
                    }) {
                        Text("Créer un compte")
                            .font(.headline)
                            .foregroundColor(.purple)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .white.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                }
                .padding(.horizontal, 40)
                .offset(y: buttonsOffset)
                .opacity(logoOpacity)
                
                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showLogin) {
            LoginView()
        }
        .fullScreenCover(isPresented: $showSignUp) {
            SignUpView()
        }
        .onAppear {
            // Animation d'apparition
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                buttonsOffset = 0
            }
        }
    }
}

#Preview {
    WelcomeView()
}
