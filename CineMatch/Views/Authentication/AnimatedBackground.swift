//
//  AnimatedBackground.swift
//  CineMatch
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI


struct AnimatedBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Cercles animés
            Circle()
                .fill(Color.purple.opacity(0.3))
                .frame(width: 300, height: 300)
                .blur(radius: 50)
                .offset(x: animate ? 100 : -100, y: animate ? -100 : 100)
                .animation(
                    Animation.easeInOut(duration: 8)
                        .repeatForever(autoreverses: true),
                    value: animate
                )
            
            Circle()
                .fill(Color.blue.opacity(0.3))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: animate ? -120 : 120, y: animate ? 120 : -120)
                .animation(
                    Animation.easeInOut(duration: 6)
                        .repeatForever(autoreverses: true),
                    value: animate
                )
        }
        .onAppear {
            animate = true
        }
    }
}
