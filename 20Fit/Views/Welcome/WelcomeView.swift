//
//  WelcomeView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct WelcomeView: View {
    @StateObject private var dashboardViewModel = DashboardViewModel()
    @State private var navigateToOnboarding = false
    @State private var navigateToDashboard = false
    @State private var logoOpacity: Double = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Dark charcoal background with orange gradient overlay
                ZStack {
                    Color(red: 0.15, green: 0.15, blue: 0.16)
                    
                    // Subtle orange gradient overlay
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.08),
                            Color.clear,
                            Color(red: 1.0, green: 0.5, blue: 0.2).opacity(0.05)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .ignoresSafeArea()
                
                // Subtle diagonal pattern overlay with orange accents
                PatternBackground()
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Sleek logo and tagline with orange outline
                    VStack(spacing: 16) {
                        ZStack {
                            // Orange outline glow
                            Text("TWENTYFIT")
                                .font(.system(size: 56, weight: .black, design: .default))
                                .foregroundColor(.clear)
                                .tracking(-1.5)
                                .italic()
                                .overlay(
                                    Text("TWENTYFIT")
                                        .font(.system(size: 56, weight: .black, design: .default))
                                        .tracking(-1.5)
                                        .italic()
                                        .foregroundColor(Color(red: 1.0, green: 0.4, blue: 0.1))
                                        .blur(radius: 2)
                                        .offset(x: 0, y: 0)
                                )
                            
                            // White text on top
                            Text("TWENTYFIT")
                                .font(.system(size: 56, weight: .black, design: .default))
                                .foregroundColor(.white)
                                .tracking(-1.5)
                                .italic()
                                .shadow(color: Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.3), radius: 8, x: 0, y: 0)
                        }
                        .opacity(logoOpacity)
                        
                        Text("BUILT FOR BETTER.")
                            .font(.system(size: 15, weight: .medium, design: .default))
                            .foregroundColor(.white.opacity(0.9))
                            .tracking(1.5)
                            .italic()
                            .shadow(color: Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.2), radius: 4, x: 0, y: 0)
                            .opacity(logoOpacity)
                    }
                    
                    Spacer()
                    
                    // Subtle continue button
                    Button(action: {
                        if dashboardViewModel.userProfile != nil {
                            navigateToDashboard = true
                        } else {
                            navigateToOnboarding = true
                        }
                    }) {
                        Text(dashboardViewModel.userProfile != nil ? "Continue" : "Get Started")
                            .font(.system(size: 16, weight: .medium, design: .default))
                            .foregroundColor(.white.opacity(0.7))
                            .tracking(0.5)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 32)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.2),
                                                Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.3),
                                                Color.white.opacity(0.2)
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .padding(.bottom, 60)
                    .opacity(logoOpacity)
                }
            }
            .navigationDestination(isPresented: $navigateToOnboarding) {
                OnboardingView()
            }
            .navigationDestination(isPresented: $navigateToDashboard) {
                MainTabView()
            }
        }
        .onAppear {
            dashboardViewModel.loadData()
            // Fade in animation
            withAnimation(.easeIn(duration: 1.2)) {
                logoOpacity = 1.0
            }
        }
    }
}

// Subtle diagonal pattern background with orange accents
struct PatternBackground: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(0..<8) { row in
                    ForEach(0..<6) { col in
                        let isOrangeAccent = (row + col) % 5 == 0
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isOrangeAccent 
                                ? Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.15)
                                : Color(red: 0.12, green: 0.12, blue: 0.13))
                            .frame(width: 80, height: 120)
                            .rotationEffect(.degrees(45))
                            .offset(
                                x: CGFloat(col) * 120 - 100 + CGFloat(row) * 40,
                                y: CGFloat(row) * 140 - 200 + CGFloat(col) * 20
                            )
                            .opacity(isOrangeAccent ? 0.4 : 0.3)
                    }
                }
            }
        }
    }
}

#Preview {
    WelcomeView()
}

#Preview {
    WelcomeView()
}

