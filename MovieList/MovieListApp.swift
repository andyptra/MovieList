//
//  MovieListApp.swift
//  MovieList
//
//  Created by Andy on 25/08/25.
//

import SwiftUI

@main
struct MovieListApp: App {
    let persistenceController = PersistenceController.shared
    let cacheSyncService = CacheSyncService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(cacheSyncService)
                .onAppear {
                    // Initialize cache sync service
                    cacheSyncService.updateCacheStats()
                }
        }
    }
}
