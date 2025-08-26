//
//  APIConfig.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation

// MARK: - API Configuration
struct APIConfig {
    // Base URL for OMDb API
    static let baseURL = "https://www.omdbapi.com"
    static let posterBaseURL = "https://img.omdbapi.com"
    
    // API Key - configured in Info.plist for security
    // Falls back to environment variable, then development key
    static var apiKey: String {
        // Try to get from Info.plist first (production)
        if let key = Bundle.main.object(forInfoDictionaryKey: "OMDB_API_KEY") as? String, !key.isEmpty {
            return key
        }
        
        // Fallback to environment variable (development)
        if let key = ProcessInfo.processInfo.environment["OMDB_API_KEY"], !key.isEmpty {
            return key
        }
        
        // Fallback API key for development
        return "8db91970"
    }
    
    // Check if API key is configured
    static var isConfigured: Bool {
        return !apiKey.isEmpty && apiKey != "YOUR_API_KEY_HERE"
    }
}

// MARK: - API Endpoints
extension APIConfig {
    enum Endpoint {
        case searchMovies(query: String, page: Int = 1)
        case movieDetail(imdbID: String)
        case moviePoster(imdbID: String)
        
        var url: URL? {
            var components = URLComponents()
            components.scheme = "https"
            components.host = "www.omdbapi.com"
            
            var queryItems = [URLQueryItem(name: "apikey", value: APIConfig.apiKey)]
            
            switch self {
            case .searchMovies(let query, let page):
                queryItems.append(URLQueryItem(name: "s", value: query))
                queryItems.append(URLQueryItem(name: "type", value: "movie"))
                queryItems.append(URLQueryItem(name: "page", value: String(page)))
                
            case .movieDetail(let imdbID):
                queryItems.append(URLQueryItem(name: "i", value: imdbID))
                queryItems.append(URLQueryItem(name: "plot", value: "full"))
                
            case .moviePoster(let imdbID):
                components.host = "img.omdbapi.com"
                queryItems = [URLQueryItem(name: "apikey", value: APIConfig.apiKey)]
                queryItems.append(URLQueryItem(name: "i", value: imdbID))
            }
            
            components.queryItems = queryItems
            return components.url
        }
    }
}

// MARK: - Network Configuration
extension APIConfig {
    static var urlSessionConfiguration: URLSessionConfiguration {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.httpMaximumConnectionsPerHost = 4
        return config
    }
}