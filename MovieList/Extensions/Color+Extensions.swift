//
//  Color+Extensions.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

extension Color {
    // MARK: - App Color Palette
    
    // Primary Colors
    static let appPrimary = Color(red: 0.2, green: 0.4, blue: 0.9) // Blue
    static let appSecondary = Color(red: 0.6, green: 0.3, blue: 0.8) // Purple
    static let appAccent = Color(red: 0.9, green: 0.5, blue: 0.2) // Orange
    
    // Background Colors
    static let appBackground = Color(.systemBackground)
    static let appSecondaryBackground = Color(.secondarySystemBackground)
    static let appTertiaryBackground = Color(.tertiarySystemBackground)
    
    // Text Colors
    static let appPrimaryText = Color(.label)
    static let appSecondaryText = Color(.secondaryLabel)
    static let appTertiaryText = Color(.tertiaryLabel)
    
    // Gradient Colors
    static let gradientStart = Color.appPrimary
    static let gradientEnd = Color.appSecondary
    
    // Status Colors
    static let appSuccess = Color.green
    static let appWarning = Color.orange
    static let appError = Color.red
    
    // Card and Surface Colors
    static let cardBackground = Color(.systemBackground)
    static let cardBorder = Color(.separator)
    
    // Button Colors
    static let buttonPrimary = Color.appPrimary
    static let buttonSecondary = Color(.systemGray)
    static let buttonDisabled = Color(.systemGray4)
    
    // MARK: - Convenience Initializers
    
    /// Creates a color from hex string
    /// - Parameter hex: Hex string (e.g., "#FF0000" or "FF0000")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - App Gradients
extension LinearGradient {
    static let appPrimaryGradient = LinearGradient(
        colors: [Color.gradientStart, Color.gradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let appCardGradient = LinearGradient(
        colors: [Color.appBackground, Color.appSecondaryBackground],
        startPoint: .top,
        endPoint: .bottom
    )
}