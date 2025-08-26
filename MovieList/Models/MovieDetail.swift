//
//  MovieDetail.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation

// MARK: - Movie Detail Response (for OMDb API title details)
struct MovieDetail: Codable, Identifiable {
    let title: String
    let year: String
    let rated: String
    let released: String
    let runtime: String
    let genre: String
    let director: String
    let writer: String
    let actors: String
    let plot: String
    let language: String
    let country: String
    let awards: String
    let poster: String
    let ratings: [Rating]?
    let metascore: String
    let imdbRating: String
    let imdbVotes: String
    let imdbID: String
    let type: String
    let dvd: String
    let boxOffice: String
    let production: String
    let website: String
    let response: String
    let error: String?
    
    var id: String { imdbID }
    
    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case rated = "Rated"
        case released = "Released"
        case runtime = "Runtime"
        case genre = "Genre"
        case director = "Director"
        case writer = "Writer"
        case actors = "Actors"
        case plot = "Plot"
        case language = "Language"
        case country = "Country"
        case awards = "Awards"
        case poster = "Poster"
        case ratings = "Ratings"
        case metascore = "Metascore"
        case imdbRating
        case imdbVotes
        case imdbID
        case type = "Type"
        case dvd = "DVD"
        case boxOffice = "BoxOffice"
        case production = "Production"
        case website = "Website"
        case response = "Response"
        case error = "Error"
    }
    
    // Computed properties for better data handling
    var rating: Double {
        Double(imdbRating) ?? 0.0
    }
    
    var displayYear: String {
        year != "N/A" ? year : "Unknown"
    }
    
    var displayRating: String {
        if rating > 0 {
            return "\(imdbRating)/10"
        }
        return "No rating"
    }
    
    var displayRuntime: String {
        runtime != "N/A" ? runtime : "Unknown"
    }
    
    var displayPlot: String {
        plot != "N/A" ? plot : "No plot available"
    }
    
    var displayDirector: String {
        director != "N/A" ? director : "Unknown"
    }
    
    var displayActors: String {
        actors != "N/A" ? actors : "Unknown"
    }
    
    var displayGenre: String {
        genre != "N/A" ? genre : "Unknown"
    }
    
    var image: String? {
        poster != "N/A" ? poster : nil
    }
    
    // Convert to basic Movie model for list display
    func toMovie() -> Movie {
        return Movie(
            imdbID: imdbID,
            title: title,
            year: year,
            poster: poster != "N/A" ? poster : nil,
            type: type
        )
    }
}

// MARK: - Supporting Models
struct Rating: Codable {
    let source: String
    let value: String
    
    enum CodingKeys: String, CodingKey {
        case source = "Source"
        case value = "Value"
    }
}

// MARK: - Error Response
struct APIError: Codable {
    let error: String
    let response: String
    
    enum CodingKeys: String, CodingKey {
        case error = "Error"
        case response = "Response"
    }
}
