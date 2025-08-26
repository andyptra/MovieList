//
//  OnboardingView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Top section with background
                ZStack {
                    // Background gradient
                    LinearGradient.appPrimaryGradient
                        .ignoresSafeArea()
                    
                    VStack(spacing: 24) {
                        Spacer()
                        
                        // App icon or logo placeholder
                        Image(systemName: "play.rectangle.fill")
                            .font(.poppinsRegular(size: 80))
                            .foregroundColor(.white)
                        
                        VStack(spacing: 12) {
                            Text("Welcome to")
                                .font(.poppinsRegular(size: 24))
                                .foregroundColor(.white.opacity(0.9))
                            
                            Text("MovieList")
                                .font(.poppinsSemiBold(size: 36))
                                .foregroundColor(.white)
                        }
                        
                        Text("Discover and explore your favorite movies")
                            .font(.poppinsRegular(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Spacer()
                    }
                }
                .frame(height: geometry.size.height * 0.6)
                Spacer(minLength: 20)
                // Bottom section with features and button
                VStack(spacing: 32) {
                    
                    VStack(spacing: 24) {
                        // Feature highlights
                        FeatureRow(
                            icon: "magnifyingglass",
                            title: "Search Movies",
                            description: "Find any movie instantly"
                        )
                        
                        FeatureRow(
                            icon: "wifi.slash",
                            title: "Offline Access",
                            description: "Access your saved movies anytime"
                        )
                    }
                    .padding(.horizontal, 32)
                    
                    // Get Started button
                    VStack(spacing: 16) {
                        CustomButton(
                            title: "Get Started",
                            style: .primary,
                            height: 56
                        ) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                isOnboardingComplete = true
                            }
                        }
                        
                        Text("Start exploring movies now")
                            .font(.poppinsRegular(size: 14))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer(minLength: 20)
                }
                .background(Color(.systemBackground))
            }
        }
    }
}

// MARK: - Feature Row Component
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .font(.poppinsRegular(size: 24))
                .foregroundColor(.appPrimary)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(Color.appPrimary.opacity(0.1))
                )
            
            // Text content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.poppinsSemiBold(size: 16))
                    .foregroundColor(.appPrimaryText)
                
                Text(description)
                    .font(.poppinsRegular(size: 14))
                    .foregroundColor(.appSecondaryText)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .truncationMode(.tail)
            }
            
            Spacer()
        }
    }
}

// MARK: - Preview
#Preview {
    OnboardingView(isOnboardingComplete: .constant(false))
}
