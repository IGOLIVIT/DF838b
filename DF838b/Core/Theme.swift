//
//  Theme.swift
//  DF838b
//

import SwiftUI

struct Theme {
    static let spacing: CGFloat = 8
    static let spacingMedium: CGFloat = 12
    static let spacingLarge: CGFloat = 16
    static let spacingXLarge: CGFloat = 24
    static let spacingXXLarge: CGFloat = 32
    
    static let cornerRadius: CGFloat = 16
    static let cornerRadiusLarge: CGFloat = 24
    
    static let buttonHeight: CGFloat = 50
    static let cardPadding: CGFloat = 20
    
    // Colors from Assets
    static var appBackground: Color {
        Color("AppBackground")
    }
    
    static var cardBackground: Color {
        Color("CardBackground")
    }
    
    static var primaryText: Color {
        Color("PrimaryText")
    }
    
    static var secondaryText: Color {
        Color("SecondaryText")
    }
    
    static var primaryAccent: Color {
        Color("PrimaryAccent")
    }
    
    static var accentGlow: Color {
        Color("AccentGlow")
    }
    
    static var danger: Color {
        Color("Danger")
    }
    
    static var success: Color {
        Color("Success")
    }
    
    static var nodeInactive: Color {
        Color("NodeInactive")
    }
    
    static var nodeActive: Color {
        Color("NodeActive")
    }
    
    // Gradients
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.027, green: 0.106, blue: 0.176),
                Color(red: 0.478, green: 0.333, blue: 1.0)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.200, green: 0.839, blue: 0.910),
                Color(red: 0.478, green: 0.333, blue: 1.0)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}
