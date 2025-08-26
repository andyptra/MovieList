//
//  StateView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

/// A reusable component to handle different app states following KISS principle
struct StateView: View {
    let state: AppState
    let onRetry: (() -> Void)?
    
    init(state: AppState, onRetry: (() -> Void)? = nil) {
        self.state = state
        self.onRetry = onRetry
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: state.iconName)
                .font(.poppinsRegular(size: 50))
                .foregroundColor(.white.opacity(0.6))
            
            Text(state.title)
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.white)
            
            Text(state.message)
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if let onRetry = onRetry, state.showRetryButton {
                Button("Try Again") {
                    onRetry()
                }
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.2))
                )
                .padding(.top, 8)
            }
        }
        .padding()
    }
}

/// Represents different states the app can be in
enum AppState {
    case empty
    case networkError
    case offline
    case offlineSearch
    case offlineDetail
    
    var iconName: String {
        switch self {
        case .empty:
            return "magnifyingglass"
        case .networkError:
            return "wifi.exclamationmark"
        case .offline:
            return "wifi.slash"
        case .offlineSearch:
            return "wifi.slash"
        case .offlineDetail:
            return "wifi.slash"
        }
    }
    
    var title: String {
        switch self {
        case .empty:
            return "No Movies Found"
        case .networkError:
            return "Connection Error"
        case .offline:
            return "You're Offline"
        case .offlineSearch:
            return "You're Offline"
        case .offlineDetail:
            return "You're Offline"
        }
    }
    
    var message: String {
        switch self {
        case .empty:
            return "Try searching for a different movie title or check your spelling."
        case .networkError:
            return "Unable to connect to the server. Please check your internet connection and try again."
        case .offline:
            return "No cached data available. Connect to the internet to browse movies."
        case .offlineSearch:
            return "Connect to the internet to search movies."
        case .offlineDetail:
            return "No cached data available. Connect to the internet to see detail movies."
        }
    }
    
    var showRetryButton: Bool {
        switch self {
        case .empty:
            return false
        case .networkError, .offline, .offlineSearch, .offlineDetail:
            return true
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        StateView(state: .empty)
        StateView(state: .networkError) {
            print("Retry tapped")
        }
        StateView(state: .offline) {
            print("Retry tapped")
        }
        StateView(state: .offlineSearch) {
            print("Retry tapped")
        }
        StateView(state: .offlineDetail) {
            print("Retry tapped")
        }
    }
    .background(
        LinearGradient(
            gradient: Gradient(colors: [Color.black, Color.gray.opacity(0.8)]),
            startPoint: .top,
            endPoint: .bottom
        )
    )
}