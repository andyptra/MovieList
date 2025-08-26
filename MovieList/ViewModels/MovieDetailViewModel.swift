//
//  MovieDetailViewModel.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import os.log

@MainActor
final class MovieDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var movieDetail: MovieDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let repository: MovieRepositoryProtocol
    private let logger = Logger(subsystem: "MovieList", category: "MovieDetailViewModel")
    
    // MARK: - Computed Properties
    var hasError: Bool {
        errorMessage != nil
    }
    
    /// Determines the appropriate state to show when movie detail loading fails
    func determineErrorState() -> AppState {
        guard let errorMessage = errorMessage else { return .empty }
        
        if errorMessage.contains("No internet connection available") {
            return .offlineDetail
        } else if errorMessage.contains("Server error") || errorMessage.contains("Connection") {
            return .networkError
        } else {
            return .empty
        }
    }
    
    // MARK: - Initialization
    init(repository: MovieRepositoryProtocol = MovieRepository()) {
        self.repository = repository
    }
    
    // MARK: - Public Methods
    
    /// Load movie detail by IMDb ID
    func loadMovieDetail(imdbID: String) {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        movieDetail = nil
        logger.info("Loading movie detail for IMDb ID: \(imdbID)")
        
        Task {
            do {
                let detail = try await repository.getMovieDetail(imdbID: imdbID)
                
                await MainActor.run {
                    self.movieDetail = detail
                    self.isLoading = false
                    self.logger.info("Successfully loaded movie detail: \(detail.title)")
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.handleError(error)
                }
            }
        }
    }
    
    /// Clear any error messages
    func clearError() {
        errorMessage = nil
    }
    
    /// Get MovieDetailEntity for the current movie detail (for image caching)
    func getMovieDetailEntity() -> MovieDetailEntity? {
        guard let movieDetail = movieDetail,
              let repository = repository as? MovieRepository else { return nil }
        return repository.getMovieDetailEntity(by: movieDetail.imdbID)
    }
    
    // MARK: - Private Methods
    
    /// Handle errors with appropriate user messaging
    private func handleError(_ error: Error) {
        logger.error("Error loading movie detail: \(error.localizedDescription)")
        
        // Check for network connection errors in the error description
        let errorDescription = error.localizedDescription.lowercased()
        if errorDescription.contains("no internet connection") || 
           errorDescription.contains("network connection") ||
           errorDescription.contains("offline") ||
           errorDescription.contains("not connected to the internet") {
            errorMessage = "No internet connection available"
            return
        }
        
        if let apiError = error as? APIClientError {
            switch apiError {
            case .apiKeyNotConfigured:
                errorMessage = "Please configure your OMDb API key to continue."
            case .networkError:
                errorMessage = "No internet connection available"
            case .invalidMovieID:
                errorMessage = "Invalid movie selected."
            case .httpError(let code):
                if code == 404 {
                    errorMessage = "Movie details not found."
                } else if code == 429 {
                    errorMessage = "Too many requests. Please try again later."
                } else {
                    errorMessage = "Server error. Please try again."
                }
            default:
                errorMessage = apiError.localizedDescription
            }
        } else {
            errorMessage = "Failed to load movie details. Please try again."
        }
    }
}