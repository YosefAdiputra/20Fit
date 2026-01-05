//
//  TwentyFitLogo.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct TwentyFitLogo: View {
    var size: CGFloat = 120
    @State private var animate = false
    
    var body: some View {
        ZStack {
            // Background circle with subtle gradient
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 1.0, green: 0.4, blue: 0.1).opacity(0.15),
                            Color(red: 1.0, green: 0.5, blue: 0.2).opacity(0.08)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            
            // Geometric "20" design
            ZStack {
                // Number "2" - stylized with motion
                ZStack {
                    // Main "2" shape
                    Text("2")
                        .font(.system(size: size * 0.5, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .offset(x: -size * 0.12, y: 0)
                    
                    // Motion accent line
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: size * 0.15, height: 3)
                        .offset(x: -size * 0.12, y: size * 0.15)
                        .opacity(0.8)
                }
                
                // Number "0" - circular with energy burst
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: size * 0.08
                        )
                        .frame(width: size * 0.4, height: size * 0.4)
                        .offset(x: size * 0.12, y: 0)
                    
                    // Inner highlight
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.tfPrimary.opacity(0.3),
                                    Color.clear
                                ]),
                                startPoint: .topLeading,
                                endPoint: .center
                            )
                        )
                        .frame(width: size * 0.25, height: size * 0.25)
                        .offset(x: size * 0.12, y: 0)
                    
                    // Energy burst lines (3 lines radiating from top)
                    ForEach(0..<3) { index in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(Color.tfPrimary)
                            .frame(width: size * 0.08, height: 2)
                            .offset(
                                x: size * 0.12 + cos(Double(index - 1) * 0.5) * size * 0.22,
                                y: sin(Double(index - 1) * 0.5) * size * 0.22
                            )
                            .opacity(0.6)
                    }
                }
            }
        }
        .shadow(color: Color.tfPrimary.opacity(0.3), radius: 15, x: 0, y: 5)
    }
}

struct TwentyFitLogoSimple: View {
    var size: CGFloat = 80
    
    var body: some View {
        ZStack {
            // Simplified version - just "20" with gradient
            HStack(spacing: size * 0.08) {
                Text("2")
                    .font(.system(size: size * 0.6, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Circular "0"
                ZStack {
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: size * 0.1
                        )
                        .frame(width: size * 0.5, height: size * 0.5)
                }
            }
        }
    }
}

// Icon version for tab bar and small contexts
struct TwentyFitIcon: View {
    var size: CGFloat = 32
    
    var body: some View {
        ZStack {
            // Compact icon design
            HStack(spacing: size * 0.15) {
                // Stylized "2"
                Text("2")
                    .font(.system(size: size * 0.7, weight: .black, design: .rounded))
                    .foregroundColor(.tfPrimary)
                
                // Compact "0" circle
                Circle()
                    .stroke(Color.tfPrimary, lineWidth: size * 0.15)
                    .frame(width: size * 0.5, height: size * 0.5)
            }
        }
    }
}

