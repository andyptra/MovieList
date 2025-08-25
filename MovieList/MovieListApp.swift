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

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
