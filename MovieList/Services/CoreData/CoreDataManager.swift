//
//  CoreDataManager.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    private init() {}
    
    // MARK: - Core Data Stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MovieList")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Core Data Saving Support
    
    func saveContext() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - Movie Operations
    
    /// Save or update a movie in CoreData
    func saveMovie(_ movie: Movie) {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "imdbID == %@", movie.imdbID)
        
        do {
            let existingMovies = try context.fetch(fetchRequest)
            
            if let existingMovie = existingMovies.first {
                // Update existing movie
                existingMovie.update(from: movie)
            } else {
                // Create new movie
                _ = MovieEntity(from: movie, context: context)
            }
            
            saveContext()
        } catch {
            print("Error saving movie: \(error)")
        }
    }
    
    /// Save multiple movies in CoreData
    func saveMovies(_ movies: [Movie]) {
        for movie in movies {
            saveMovie(movie)
        }
    }
    
    /// Fetch a movie by imdbID
    func fetchMovieEntity(by imdbID: String) -> MovieEntity? {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "imdbID == %@", imdbID)
        fetchRequest.fetchLimit = 1
        
        do {
            let movies = try context.fetch(fetchRequest)
            return movies.first
        } catch {
            print("Error fetching movie: \(error)")
            return nil
        }
    }
    
    /// Fetch all cached movies
    func fetchAllMovies() -> [MovieEntity] {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "lastUpdated", ascending: false)]
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Error fetching all movies: \(error)")
            return []
        }
    }
    
    /// Fetch movies by search term
    func fetchMovies(searchTerm: String) -> [MovieEntity] {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchTerm)
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "lastUpdated", ascending: false)]
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Error fetching movies by search term: \(error)")
            return []
        }
    }
    

    
    /// Delete a movie from CoreData
    func deleteMovie(by imdbID: String) {
        if let movie = fetchMovieEntity(by: imdbID) {
            context.delete(movie)
            saveContext()
        }
    }
    
    // MARK: - Movie Detail Operations
    
    /// Save or update movie detail in CoreData
    func saveMovieDetail(_ movieDetail: MovieDetail) {
        let fetchRequest: NSFetchRequest<MovieDetailEntity> = MovieDetailEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "imdbID == %@", movieDetail.imdbID)
        
        do {
            let existingDetails = try context.fetch(fetchRequest)
            
            if let existingDetail = existingDetails.first {
                // Update existing detail
                existingDetail.update(from: movieDetail)
            } else {
                // Create new detail
                let newDetail = MovieDetailEntity(from: movieDetail, context: context)
                
                // Link to movie if exists
                if let movie = fetchMovieEntity(by: movieDetail.imdbID) {
                    movie.movieDetail = newDetail
                    newDetail.movie = movie
                }
            }
            
            saveContext()
        } catch {
            print("Error saving movie detail: \(error)")
        }
    }
    
    /// Fetch movie detail by imdbID
    func fetchMovieDetail(by imdbID: String) -> MovieDetailEntity? {
        let fetchRequest: NSFetchRequest<MovieDetailEntity> = MovieDetailEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "imdbID == %@", imdbID)
        fetchRequest.fetchLimit = 1
        
        do {
            let details = try context.fetch(fetchRequest)
            return details.first
        } catch {
            print("Error fetching movie detail: \(error)")
            return nil
        }
    }
    
    /// Delete movie detail from CoreData
    func deleteMovieDetail(by imdbID: String) {
        if let detail = fetchMovieDetail(by: imdbID) {
            context.delete(detail)
            saveContext()
        }
    }
    
    // MARK: - Cache Management
    
    /// Clear all cached data
    func clearAllCache() {
        let movieFetchRequest: NSFetchRequest<NSFetchRequestResult> = MovieEntity.fetchRequest()
        let movieDeleteRequest = NSBatchDeleteRequest(fetchRequest: movieFetchRequest)
        
        let detailFetchRequest: NSFetchRequest<NSFetchRequestResult> = MovieDetailEntity.fetchRequest()
        let detailDeleteRequest = NSBatchDeleteRequest(fetchRequest: detailFetchRequest)
        
        do {
            try context.execute(movieDeleteRequest)
            try context.execute(detailDeleteRequest)
            saveContext()
        } catch {
            print("Error clearing cache: \(error)")
        }
    }
    
    /// Clear stale cache entries
    func clearStaleCache() {
        let movies = fetchAllMovies()
        for movie in movies {
            if movie.isStale {
                context.delete(movie)
            }
        }
        
        let detailFetchRequest: NSFetchRequest<MovieDetailEntity> = MovieDetailEntity.fetchRequest()
        do {
            let details = try context.fetch(detailFetchRequest)
            for detail in details {
                if detail.isStale {
                    context.delete(detail)
                }
            }
        } catch {
            print("Error fetching movie details for stale cleanup: \(error)")
        }
        
        saveContext()
    }
    
    /// Get cache statistics
    func getCacheStats() -> (movieCount: Int, detailCount: Int) {
        let movieCount = fetchAllMovies().count
        
        let detailFetchRequest: NSFetchRequest<MovieDetailEntity> = MovieDetailEntity.fetchRequest()
        let detailCount = (try? context.fetch(detailFetchRequest).count) ?? 0
        
        return (movieCount: movieCount, detailCount: detailCount)
    }
    
    /// Check if there are any cached movies
    func hasCachedMovies() -> Bool {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.fetchLimit = 1
        
        do {
            let count = try context.count(for: fetchRequest)
            return count > 0
        } catch {
            print("Error checking cached movies: \(error)")
            return false
        }
    }
}