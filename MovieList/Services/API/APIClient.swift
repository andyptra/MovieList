//
//  APIClient.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import os.log

// MARK: - API Client Protocol
protocol APIClientProtocol {
    func searchMovies(query: String, page: Int) async throws -> [Movie]
    func searchMoviesWithResponse(query: String, page: Int) async throws -> SearchResponse
    func fetchMovieDetail(imdbID: String) async throws -> MovieDetail
}

// MARK: - API Client Implementation
final class APIClient: APIClientProtocol {
    
    // MARK: - Properties
    private let session: URLSession
    private let logger = Logger(subsystem: "MovieList", category: "APIClient")
    
    // MARK: - Initialization
    init(session: URLSession = URLSession(configuration: APIConfig.urlSessionConfiguration)) {
        self.session = session
    }
    
    // MARK: - Public Methods
    
    /// Search movies by query with pagination
    func searchMovies(query: String, page: Int = 1) async throws -> [Movie] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw APIClientError.invalidQuery
        }
        
        guard let url = APIConfig.Endpoint.searchMovies(query: query, page: page).url else {
            throw APIClientError.invalidURL
        }
        
        let response: SearchResponse = try await performRequest(url: url)
        
        if response.response == "False" {
            if let error = response.error {
                logger.error("Search API Error: \(error)")
                throw APIClientError.apiError(error)
            }
            throw APIClientError.apiError("Search failed")
        }
        
        // Convert search results to movies and remove duplicates
        let movies = response.search?.map { $0.toMovie() } ?? []
        
        // Remove duplicates based on imdbID
        var uniqueMovies: [Movie] = []
        var seenIDs: Set<String> = []
        
        for movie in movies {
            if !seenIDs.contains(movie.imdbID) {
                seenIDs.insert(movie.imdbID)
                uniqueMovies.append(movie)
            }
        }
        
        return uniqueMovies
    }
    
    /// Search movies by query with pagination - returns full SearchResponse
    func searchMoviesWithResponse(query: String, page: Int = 1) async throws -> SearchResponse {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw APIClientError.invalidQuery
        }
        
        guard let url = APIConfig.Endpoint.searchMovies(query: query, page: page).url else {
            throw APIClientError.invalidURL
        }
        
        let response: SearchResponse = try await performRequest(url: url)
        
        if response.response == "False" {
            if let error = response.error {
                logger.error("Search API Error: \(error)")
                throw APIClientError.apiError(error)
            }
            throw APIClientError.apiError("Search failed")
        }
        
        return response
    }
    
    /// Fetch detailed movie information by IMDb ID
    func fetchMovieDetail(imdbID: String) async throws -> MovieDetail {
        guard !imdbID.isEmpty else {
            throw APIClientError.invalidMovieID
        }
        
        guard let url = APIConfig.Endpoint.movieDetail(imdbID: imdbID).url else {
            throw APIClientError.invalidURL
        }
        
        let response: MovieDetail = try await performRequest(url: url)
        
        if response.response == "False" {
            if let error = response.error {
                logger.error("Detail API Error: \(error)")
                throw APIClientError.apiError(error)
            }
            throw APIClientError.apiError("Movie details not found")
        }
        
        return response
    }
    
    // MARK: - Private Methods
    
    /// Generic method to perform HTTP requests
    private func performRequest<T: Codable>(url: URL) async throws -> T {
        do {
            logger.info("Making request to: \(url.absoluteString)")
            
            let (data, response) = try await session.data(from: url)
            
            // Check HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIClientError.invalidResponse
            }
            
            guard 200...299 ~= httpResponse.statusCode else {
                logger.error("HTTP Error: \(httpResponse.statusCode)")
                throw APIClientError.httpError(httpResponse.statusCode)
            }
            
            // Decode JSON response
            let decoder = JSONDecoder()
            let result = try decoder.decode(T.self, from: data)
            
            logger.info("Successfully decoded response")
            return result
            
        } catch let decodingError as DecodingError {
            logger.error("Decoding error: \(decodingError.localizedDescription)")
            throw APIClientError.decodingError(decodingError)
        } catch let error as APIClientError {
            throw error
        } catch {
            logger.error("Network error: \(error.localizedDescription)")
            throw APIClientError.networkError(error)
        }
    }
}

// MARK: - API Client Errors
enum APIClientError: Error, LocalizedError {
    case invalidURL
    case invalidQuery
    case invalidMovieID
    case invalidResponse
    case httpError(Int)
    case networkError(Error)
    case decodingError(DecodingError)
    case apiError(String)
    case apiKeyNotConfigured
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidQuery:
            return "Please enter a search term"
        case .invalidMovieID:
            return "Invalid movie ID"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let code):
            return "Server error (\(code))"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError:
            return "Failed to process server response"
        case .apiError(let message):
            return message
        case .apiKeyNotConfigured:
            return "API key not configured. Please check API setup."
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .httpError(let code):
            return code >= 500 || code == 429 // Server errors and rate limiting
        case .networkError:
            return true
        default:
            return false
        }
    }
}