//
//  CustomButton.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

// MARK: - Button Style Enum
enum ButtonStyle {
    case primary
    case secondary
    case outline
    
    var backgroundColor: Color {
        switch self {
        case .primary:
            return Color.buttonPrimary
        case .secondary:
            return Color.buttonSecondary
        case .outline:
            return Color.clear
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary:
            return Color.white
        case .secondary:
            return Color.white
        case .outline:
            return Color.buttonPrimary
        }
    }
    
    var borderColor: Color {
        switch self {
        case .primary, .secondary:
            return Color.clear
        case .outline:
            return Color.buttonPrimary
        }
    }
}

// MARK: - Custom Button Component
struct CustomButton: View {
    let title: String
    let style: ButtonStyle
    let action: () -> Void
    
    // Optional parameters with sensible defaults
    var isDisabled: Bool = false
    var cornerRadius: CGFloat = 12
    var height: CGFloat = 50
    
    init(
        title: String,
        style: ButtonStyle = .primary,
        isDisabled: Bool = false,
        cornerRadius: CGFloat = 12,
        height: CGFloat = 50,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.isDisabled = isDisabled
        self.cornerRadius = cornerRadius
        self.height = height
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.poppinsSemiBold(size: 16))
                .foregroundColor(isDisabled ? Color.gray : style.foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(isDisabled ? Color.gray.opacity(0.3) : style.backgroundColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .stroke(style.borderColor, lineWidth: style == .outline ? 2 : 0)
                        )
                )
        }
        .disabled(isDisabled)
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        CustomButton(title: "Primary Button", style: .primary) {
            print("Primary button tapped")
        }
        
        CustomButton(title: "Secondary Button", style: .secondary) {
            print("Secondary button tapped")
        }
        
        CustomButton(title: "Outline Button", style: .outline) {
            print("Outline button tapped")
        }
        
        CustomButton(title: "Disabled Button", style: .primary, isDisabled: true) {
            print("This won't be called")
        }
    }
    .padding()
}