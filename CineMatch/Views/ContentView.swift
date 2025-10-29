//
//  ContentView.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authService = AuthService.shared
    @StateObject private var networkMonitor = NetworkMonitor.shared
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                MainTabView()
                    .transition(.opacity)
            } else {
                WelcomeView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: authService.isAuthenticated)
        .overlay(alignment: .top) {
            if !networkMonitor.isConnected {
                NetworkBanner()
            }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home
            NavigationView {
                HomeViewPlaceholder()
            }
            .tabItem {
                Label("Accueil", systemImage: "house.fill")
            }
            .tag(0)
            
            // Search
            NavigationView {
                SearchViewPlaceholder()
            }
            .tabItem {
                Label("Recherche", systemImage: "magnifyingglass")
            }
            .tag(1)
            
            // Lists
            NavigationView {
                ListsViewPlaceholder()
            }
            .tabItem {
                Label("Listes", systemImage: "list.bullet")
            }
            .tag(2)
            
            // Groups
            NavigationView {
                GroupsViewPlaceholder()
            }
            .tabItem {
                Label("Groupes", systemImage: "person.3.fill")
            }
            .tag(3)
            
            // Profile
            NavigationView {
                ProfileViewPlaceholder()
            }
            .tabItem {
                Label("Profil", systemImage: "person.fill")
            }
            .tag(4)
        }
        .accentColor(.purple)
    }
}

// MARK: - Network Banner
struct NetworkBanner: View {
    var body: some View {
        HStack {
            Image(systemName: "wifi.slash")
            Text("Pas de connexion internet")
                .font(.subheadline)
        }
        .foregroundColor(.white)
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.red)
        .transition(.move(edge: .top))
    }
}

// MARK: - Placeholders (à remplacer dans les prochaines étapes)
struct HomeViewPlaceholder: View {
    var body: some View {
        VStack {
            Image(systemName: "film.fill")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            Text("Accueil")
                .font(.title)
            Text("À venir dans l'Étape 6")
                .foregroundColor(.gray)
        }
        .navigationTitle("CineMatch")
    }
}

struct SearchViewPlaceholder: View {
    var body: some View {
        VStack {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            Text("Recherche")
                .font(.title)
            Text("À venir dans l'Étape 6")
                .foregroundColor(.gray)
        }
        .navigationTitle("Recherche")
    }
}

struct ListsViewPlaceholder: View {
    var body: some View {
        VStack {
            Image(systemName: "list.bullet")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            Text("Mes Listes")
                .font(.title)
            Text("À venir dans l'Étape 8")
                .foregroundColor(.gray)
        }
        .navigationTitle("Mes Listes")
    }
}

struct GroupsViewPlaceholder: View {
    var body: some View {
        VStack {
            Image(systemName: "person.3.fill")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            Text("Groupes")
                .font(.title)
            Text("À venir dans l'Étape 9")
                .foregroundColor(.gray)
        }
        .navigationTitle("Groupes")
    }
}

struct ProfileViewPlaceholder: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            
            if let user = authService.currentUser {
                Text(user.displayName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(user.email)
                    .foregroundColor(.gray)
            }
            
            Button(action: {
                try? authService.signOut()
            }) {
                Label("Se déconnecter", systemImage: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(.red)
            }
            .padding()
        }
        .navigationTitle("Profil")
    }
}

#Preview {
    ContentView()
}
