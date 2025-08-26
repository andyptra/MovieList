//
//  Movie.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation

// MARK: - Search Response (for OMDb API search)
struct SearchResponse: Codable {
    let search: [SearchResult]?
    let totalResults: String?
    let response: String
    let error: String?
    
    enum CodingKeys: String, CodingKey {
        case search = "Search"
        case totalResults
        case response = "Response"
        case error = "Error"
    }
}

// MARK: - Search Results with Pagination
struct SearchResultsWithPagination {
    let movies: [Movie]
    let totalResults: Int
    let currentPage: Int
    let hasMorePages: Bool
    
    init(movies: [Movie], totalResults: Int, currentPage: Int) {
        self.movies = movies
        self.totalResults = totalResults
        self.currentPage = currentPage
        // OMDb API returns 10 results per page
        self.hasMorePages = (currentPage * 10) < totalResults
    }
}

struct SearchResult: Codable, Identifiable {
    let title: String
    let year: String
    let imdbID: String
    let type: String
    let poster: String
    
    var id: String { imdbID }
    
    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case imdbID
        case type = "Type"
        case poster = "Poster"
    }
    
    // Convert SearchResult to Movie for unified display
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

// MARK: - Movie Model (simplified for list display)
struct Movie: Codable, Identifiable {
    let imdbID: String
    let title: String
    let year: String
    let poster: String?
    let type: String
    
    var id: String { imdbID }
    
    enum CodingKeys: String, CodingKey {
        case imdbID
        case title = "Title"
        case year = "Year"
        case poster = "Poster"
        case type = "Type"
    }
    
    // Computed properties for display
    var displayYear: String {
        year != "N/A" ? year : "Unknown"
    }
    
    var image: String? {
        poster != "N/A" ? poster : nil
    }
}