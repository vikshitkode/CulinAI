//
//  Theme.swift
//  CulinAI
//
//  Design system and theme
//

import SwiftUI

enum Theme {
    // Colors
    
    static let background = LinearGradient(
        colors: [
            Color(red: 0.98, green: 0.95, blue: 0.99), // Soft lavender
            Color(red: 0.95, green: 0.97, blue: 0.99), // Soft blue
            Color(red: 0.99, green: 0.97, blue: 0.95)  // Soft peach
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let primaryAccent = Color(red: 0.67, green: 0.47, blue: 0.82) // Soft purple
    static let secondaryAccent = Color(red: 0.98, green: 0.73, blue: 0.55) // Soft coral
    
    static let cardBackground = Color.white.opacity(0.7)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textMuted = Color.gray
    
    // MARK: - Spacing
    
    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    
    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }
    
    // MARK: - Shadow
    
    static let cardShadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) = (
        color: Color.black.opacity(0.08),
        radius: 12,
        x: 0,
        y: 4
    )
    
    // MARK: - Typography
    
    enum Typography {
        static let largeTitle: Font = .largeTitle.weight(.bold)
        static let title: Font = .title.weight(.semibold)
        static let title2: Font = .title2.weight(.semibold)
        static let title3: Font = .title3.weight(.medium)
        static let headline: Font = .headline
        static let body: Font = .body
        static let callout: Font = .callout
        static let caption: Font = .caption
    }
    
    // MARK: - Animation
    
    static let spring: Animation = .spring(response: 0.3, dampingFraction: 0.7)
    static let easeOut: Animation = .easeOut(duration: 0.2)
}

