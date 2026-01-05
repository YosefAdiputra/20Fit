//
//  Color+Theme.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

// Premium dark theme colors - Equinox-inspired
extension Color {
    static var tfBackground: Color {
        Color("TFBackground")
    }
    
    static var tfPrimary: Color {
        Color("TFPrimary")
    }
    
    static var tfAccent: Color {
        Color("TFAccent")
    }
    
    static var tfCard: Color {
        Color("TFCard")
    }
    
    // Premium green for actions
    static var tfGreen: Color {
        Color(red: 0.0, green: 0.78, blue: 0.33) // Premium vibrant green
    }
    
    static var tfGreenDark: Color {
        Color(red: 0.0, green: 0.65, blue: 0.28) // Darker green
    }
    
    // Additional premium colors
    static var tfTextPrimary: Color {
        Color.white
    }
    
    static var tfTextSecondary: Color {
        Color(white: 0.85)
    }
    
    static var tfTextTertiary: Color {
        Color(white: 0.65)
    }
    
    static var tfDivider: Color {
        Color(white: 0.25)
    }
    
    static var tfOverlay: Color {
        Color.black.opacity(0.4)
    }
}
