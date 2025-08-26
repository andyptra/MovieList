//
//  MovieEntity+CoreDataClass.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import CoreData
import UIKit

@objc(MovieEntity)
public class MovieEntity: NSManagedObject {
    
    // MARK: - Convenience Initializers
    
    /// Create a new MovieEntity from a Movie model
    convenience init(from movie: Movie, context: NSManagedObjectContext) {
        self.init(context: context)
        self.imdbID = movie.imdbID
        self.title = movie.title
        self.year = movie.year
        self.type = movie.type
        self.poster = movie.image
        self.lastUpdated = Date()
    }
    
    /// Convert MovieEntity to Movie model
    func toMovie() -> Movie {
        return Movie(
            imdbID: self.imdbID ?? "", title: self.title ?? "",
            year: self.year ?? "",
            poster: self.poster, type: self.type ?? ""
        )
    }
    
    /// Update entity with new movie data
    func update(from movie: Movie) {
        self.title = movie.title
        self.year = movie.year
        self.type = movie.type
        self.poster = movie.image
        self.lastUpdated = Date()
    }
    
    /// Check if the cached data is stale (older than 1 hour)
    var isStale: Bool {
        guard let lastUpdated = self.lastUpdated else { return true }
        return Date().timeIntervalSince(lastUpdated) > 3600 // 1 hour
    }
    
    /// Get cached image or download and cache if not available
    func getCachedImage() async -> UIImage? {
        // Return cached image if available
        if let cachedData = self.cachedImageData,
           let image = ImageCacheService.shared.base64ToImage(cachedData) {
            return image
        }
        
        // Download and cache image if poster URL is available
        guard let posterURL = self.poster,
              !posterURL.isEmpty,
              posterURL != "N/A" else {
            return nil
        }
        
        if let base64Data = await ImageCacheService.shared.downloadImageAsBase64(from: posterURL) {
            // Save to CoreData
            await MainActor.run {
                self.cachedImageData = base64Data
                try? self.managedObjectContext?.save()
            }
            return ImageCacheService.shared.base64ToImage(base64Data)
        }
        
        return nil
    }
    
    /// Get cached image synchronously (returns nil if not cached)
    func getCachedImageSync() -> UIImage? {
        guard let cachedData = self.cachedImageData else { return nil }
        return ImageCacheService.shared.base64ToImage(cachedData)
    }
    
    /// Preload and cache image
    func preloadImage() async {
        // Skip if already cached
        if cachedImageData != nil { return }
        
        guard let posterURL = self.poster,
              !posterURL.isEmpty,
              posterURL != "N/A" else {
            return
        }
        
        if let base64Data = await ImageCacheService.shared.downloadImageAsBase64(from: posterURL) {
            await MainActor.run {
                self.cachedImageData = base64Data
                try? self.managedObjectContext?.save()
            }
        }
    }
    

}

// MARK: - Core Data Properties

extension MovieEntity {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<MovieEntity> {
        return NSFetchRequest<MovieEntity>(entityName: "MovieEntity")
    }
    
    @NSManaged public var imdbID: String?
    @NSManaged public var title: String?
    @NSManaged public var year: String?
    @NSManaged public var type: String?
    @NSManaged public var poster: String?
    @NSManaged public var cachedImageData: String?
    @NSManaged public var lastUpdated: Date?
    @NSManaged public var movieDetail: MovieDetailEntity?
}

// MARK: - Identifiable

extension MovieEntity: Identifiable {
    
}
