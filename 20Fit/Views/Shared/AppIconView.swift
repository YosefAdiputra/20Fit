//
//  AppIconView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

/// App Icon Design - Premium dark theme with TWENTYFIT branding
/// This view represents the app icon at 1024x1024 size
struct AppIconView: View {
    var size: CGFloat = 1024
    
    // Computed properties to simplify expressions
    private var cornerRadius: CGFloat { size * 0.22 }
    
    private var darkBackground: Color {
        Color(red: 0.12, green: 0.12, blue: 0.13)
    }
    
    private var patternColor: Color {
        Color(red: 0.15, green: 0.14, blue: 0.13)
    }
    
    var body: some View {
        ZStack {
            backgroundLayer
            geometricPattern
            textContent
        }
        .frame(width: size, height: size)
    }
    
    private var backgroundLayer: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(darkBackground)
            .frame(width: size, height: size)
    }
    
    private var geometricPattern: some View {
        GeometryReader { geometry in
            ZStack {
                // Interlocking squares and diamond pattern
                ForEach(0..<8) { row in
                    ForEach(0..<8) { col in
                        let offsetX = CGFloat(col) * size * 0.15 - size * 0.5
                        let offsetY = CGFloat(row) * size * 0.15 - size * 0.5
                        
                        // Diamond shape
                        DiamondShape()
                            .fill(patternColor.opacity(0.15))
                            .frame(width: size * 0.12, height: size * 0.12)
                            .offset(x: offsetX, y: offsetY)
                            .rotationEffect(.degrees(45))
                        
                        // Square shape
                        RoundedRectangle(cornerRadius: size * 0.01)
                            .fill(patternColor.opacity(0.1))
                            .frame(width: size * 0.08, height: size * 0.08)
                            .offset(x: offsetX + size * 0.04, y: offsetY + size * 0.04)
                    }
                }
            }
        }
        .frame(width: size, height: size)
    }
    
    private var textContent: some View {
        VStack(spacing: size * 0.03) {
            Text("TWENTYFIT")
                .font(.system(size: size * 0.18, weight: .black, design: .default))
                .foregroundColor(.white)
                .tracking(-size * 0.003)
                .shadow(color: .white.opacity(0.8), radius: size * 0.01, x: 0, y: 0)
                .shadow(color: .white.opacity(0.4), radius: size * 0.02, x: 0, y: 0)
            
            Text("BUILT FOR BETTER.")
                .font(.system(size: size * 0.06, weight: .medium, design: .default))
                .foregroundColor(.white.opacity(0.9))
                .tracking(size * 0.002)
        }
    }
}

// Helper shape for diamond pattern
struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let width = rect.width / 2
        let height = rect.height / 2
        
        path.move(to: CGPoint(x: center.x, y: center.y - height))
        path.addLine(to: CGPoint(x: center.x + width, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + height))
        path.addLine(to: CGPoint(x: center.x - width, y: center.y))
        path.closeSubpath()
        
        return path
    }
}

// Preview helper for generating app icon
struct AppIconPreview: View {
    var body: some View {
        VStack(spacing: 40) {
            Text("App Icon Preview")
                .font(.title)
                .padding()
            
            HStack(spacing: 40) {
                // 1024x1024 (App Store)
                VStack {
                    AppIconView(size: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 44))
                    Text("1024x1024")
                        .font(.caption)
                }
                
                // 180x180 (iPhone)
                VStack {
                    AppIconView(size: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    Text("180x180")
                        .font(.caption)
                }
                
                // 120x120 (iPhone)
                VStack {
                    AppIconView(size: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                    Text("120x120")
                        .font(.caption)
                }
                
                // 60x60 (iPhone)
                VStack {
                    AppIconView(size: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    Text("60x60")
                        .font(.caption)
                }
            }
            
            Text("Use this preview to export at 1024x1024 for App Store")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding()
        }
        .padding()
    }
}

#Preview {
    AppIconPreview()
}

