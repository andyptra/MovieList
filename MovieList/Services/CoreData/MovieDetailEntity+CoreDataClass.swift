//
//  MovieDetailEntity+CoreDataClass.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import CoreData
import UIKit

@objc(MovieDetailEntity)
public class MovieDetailEntity: NSManagedObject {
    
    // MARK: - Convenience Initializers
    
    /// Create a new MovieDetailEntity from a MovieDetail model
    convenience init(from movieDetail: MovieDetail, context: NSManagedObjectContext) {
        self.init(context: context)
        self.imdbID = movieDetail.imdbID
        self.title = movieDetail.title
        self.year = movieDetail.year
        self.rated = movieDetail.rated
        self.released = movieDetail.released
        self.runtime = movieDetail.runtime
        self.genre = movieDetail.genre
        self.director = movieDetail.director
        self.writer = movieDetail.writer
        self.actors = movieDetail.actors
        self.plot = movieDetail.plot
        self.language = movieDetail.language
        self.country = movieDetail.country
        self.awards = movieDetail.awards
        self.poster = movieDetail.poster
        self.metascore = movieDetail.metascore
        self.imdbRating = movieDetail.imdbRating
        self.imdbVotes = movieDetail.imdbVotes
        self.type = movieDetail.type
        self.dvd = movieDetail.dvd
        self.boxOffice = movieDetail.boxOffice
        self.production = movieDetail.production
        self.website = movieDetail.website
        self.response = movieDetail.response
        self.error = movieDetail.error
        self.lastUpdated = Date()
    }
    
    /// Convert MovieDetailEntity to MovieDetail model
    func toMovieDetail() -> MovieDetail {
        let title = self.title ?? ""
        let year = self.year ?? ""
        let rated = self.rated ?? ""
        let released = self.released ?? ""
        let runtime = self.runtime ?? ""
        let genre = self.genre ?? ""
        let director = self.director ?? ""
        let writer = self.writer ?? ""
        let actors = self.actors ?? ""
        let plot = self.plot ?? ""
        let language = self.language ?? ""
        let country = self.country ?? ""
        let awards = self.awards ?? ""
        let metascore = self.metascore ?? ""
        let imdbRating = self.imdbRating ?? ""
        let imdbVotes = self.imdbVotes ?? ""
        let imdbID = self.imdbID ?? ""
        let type = self.type ?? ""
        let response = self.response ?? ""
        
        return MovieDetail(
            title: title,
            year: year,
            rated: rated,
            released: released,
            runtime: runtime,
            genre: genre,
            director: director,
            writer: writer,
            actors: actors,
            plot: plot,
            language: language,
            country: country,
            awards: awards,
            poster: self.poster ?? "", ratings: [],
            metascore: metascore,
            imdbRating: imdbRating,
            imdbVotes: imdbVotes,
            imdbID: imdbID,
            type: type,
            dvd: self.dvd ?? "",
            boxOffice: self.boxOffice ?? "",
            production: self.production ?? "",
            website: self.website ?? "",
            response: response,
            error: self.error
        )
    }
    
    /// Update entity with new movie detail data
    func update(from movieDetail: MovieDetail) {
        self.title = movieDetail.title
        self.year = movieDetail.year
        self.rated = movieDetail.rated
        self.released = movieDetail.released
        self.runtime = movieDetail.runtime
        self.genre = movieDetail.genre
        self.director = movieDetail.director
        self.writer = movieDetail.writer
        self.actors = movieDetail.actors
        self.plot = movieDetail.plot
        self.language = movieDetail.language
        self.country = movieDetail.country
        self.awards = movieDetail.awards
        self.poster = movieDetail.poster
        self.metascore = movieDetail.metascore
        self.imdbRating = movieDetail.imdbRating
        self.imdbVotes = movieDetail.imdbVotes
        self.type = movieDetail.type
        self.dvd = movieDetail.dvd
        self.boxOffice = movieDetail.boxOffice
        self.production = movieDetail.production
        self.website = movieDetail.website
        self.response = movieDetail.response
        self.error = movieDetail.error
        self.lastUpdated = Date()
    }
    
    /// Check if the cached data is stale (older than 24 hours)
    var isStale: Bool {
        guard let lastUpdated = self.lastUpdated else { return true }
        return Date().timeIntervalSince(lastUpdated) > 86400 // 24 hours
    }
    
    /// Get cached poster image or download and cache if not available
    func getCachedPosterImage() async -> UIImage? {
        // Return cached image if available
        if let cachedData = self.cachedPosterData,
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
                self.cachedPosterData = base64Data
                try? self.managedObjectContext?.save()
            }
            return ImageCacheService.shared.base64ToImage(base64Data)
        }
        
        return nil
    }
    
    /// Get cached poster image synchronously (returns nil if not cached)
    func getCachedPosterImageSync() -> UIImage? {
        guard let cachedData = self.cachedPosterData else { return nil }
        return ImageCacheService.shared.base64ToImage(cachedData)
    }
    
    /// Preload and cache poster image
    func preloadPosterImage() async {
        // Skip if already cached
        if cachedPosterData != nil { return }
        
        guard let posterURL = self.poster,
              !posterURL.isEmpty,
              posterURL != "N/A" else {
            return
        }
        
        if let base64Data = await ImageCacheService.shared.downloadImageAsBase64(from: posterURL) {
            await MainActor.run {
                self.cachedPosterData = base64Data
                try? self.managedObjectContext?.save()
            }
        }
    }
    

}

// MARK: - Core Data Properties

extension MovieDetailEntity {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<MovieDetailEntity> {
        return NSFetchRequest<MovieDetailEntity>(entityName: "MovieDetailEntity")
    }
    
    @NSManaged public var actors: String?
    @NSManaged public var awards: String?
    @NSManaged public var boxOffice: String?
    @NSManaged public var cachedPosterData: String?
    @NSManaged public var country: String?
    @NSManaged public var director: String?
    @NSManaged public var dvd: String?
    @NSManaged public var error: String?
    @NSManaged public var genre: String?
    @NSManaged public var imdbID: String?
    @NSManaged public var imdbRating: String?
    @NSManaged public var imdbVotes: String?
    @NSManaged public var language: String?
    @NSManaged public var lastUpdated: Date?
    @NSManaged public var metascore: String?
    @NSManaged public var plot: String?
    @NSManaged public var poster: String?
    @NSManaged public var production: String?
    @NSManaged public var rated: String?
    @NSManaged public var released: String?
    @NSManaged public var response: String?
    @NSManaged public var runtime: String?
    @NSManaged public var title: String?
    @NSManaged public var type: String?
    @NSManaged public var website: String?
    @NSManaged public var writer: String?
    @NSManaged public var year: String?
    @NSManaged public var movie: MovieEntity?
}

// MARK: - Identifiable

extension MovieDetailEntity: Identifiable {
    
}
