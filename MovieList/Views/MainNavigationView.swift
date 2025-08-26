//
//  MainNavigationView.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import SwiftUI

struct MainNavigationView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MovieListView()
            } else {
                OnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: hasCompletedOnboarding)
    }
}

#Preview {
    MainNavigationView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
