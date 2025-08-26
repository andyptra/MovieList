//
//  MovieListViewModel.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import Combine
import os.log

@MainActor
final class MovieListViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var movies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var hasSearched = false

    
    // MARK: - Pagination Properties
    @Published var isLoadingMore = false
    @Published var currentPage = 1
    @Published var totalResults = 0
    @Published var canLoadMore = false
    private var currentSearchQuery = ""
    
    // MARK: - Private Properties
    private let repository: MovieRepositoryProtocol
    private let cacheSyncService: CacheSyncService
    private let logger = Logger(subsystem: "MovieList", category: "MovieListViewModel")
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: Task<Void, Never>?
    

    
    // MARK: - Computed Properties
    var hasError: Bool {
        errorMessage != nil
    }
    
    var isEmpty: Bool {
        movies.isEmpty && !isLoading && !isSearching
    }
    
    var showWelcomeMessage: Bool {
        !hasSearched && movies.isEmpty && !isLoading && !hasInitialData
    }
    

    
    @Published var hasInitialData = false
    @Published var hasNetworkError = false
    
    // MARK: - Initialization
    init(
        repository: MovieRepositoryProtocol = MovieRepository(),
        cacheSyncService: CacheSyncService = CacheSyncService.shared
    ) {
        self.repository = repository
        self.cacheSyncService = cacheSyncService
        
        // Observe cache sync status
        cacheSyncService.$isSyncing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isSyncing in
                if !isSyncing {
                    // Refresh data after sync completes
                    self?.loadCachedMovies()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// Load initial popular movies with offline-first strategy
    func loadInitialMovies() {
        guard !isLoading && !hasInitialData else { return }
        
        isLoading = true
        errorMessage = nil
        logger.info("Loading initial movies with offline-first strategy...")
        
        // Set up pagination state for initial movies
        currentSearchQuery = "movie" // Use default search term for initial movies
        currentPage = 1
        
        Task {
            do {
                // Use searchMoviesWithPagination to get pagination info
                let searchResults = try await repository.searchMoviesWithPagination(query: "movie", page: 1)
                
                await MainActor.run {
                    self.movies = searchResults.movies
                    self.totalResults = searchResults.totalResults
                    self.currentPage = searchResults.currentPage
                    self.canLoadMore = searchResults.hasMorePages
                    self.isLoading = false
                    self.hasInitialData = true
                    self.logger.info("Successfully loaded \(searchResults.movies.count) initial movies with pagination enabled")
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.handleError(error)
                }
            }
        }
    }
    
    /// Load cached movies for offline access
    func loadCachedMovies() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        logger.info("Loading cached movies...")
        
        Task {
            do {
                let cachedMovies = try await repository.getCachedMovies()
                
                await MainActor.run {
                    self.movies = cachedMovies
                    self.isLoading = false
                    self.hasInitialData = !cachedMovies.isEmpty
                    self.logger.info("Successfully loaded \(cachedMovies.count) cached movies")
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    // Don't show error for empty cache on first launch
                    self.logger.info("No cached movies found")
                }
            }
        }
    }
    
    /// Search movies with pagination support
    func searchMovies(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedQuery.isEmpty else {
            return
        }
        
        // Require minimum 2 characters to prevent "Too many results" error
        guard trimmedQuery.count >= 2 else {
            errorMessage = "Please enter at least 2 characters to search"
            return
        }
        
        // Cancel any existing search task
        searchTask?.cancel()
        
        // Reset pagination state for new search
        currentPage = 1
        currentSearchQuery = trimmedQuery
        isSearching = true
        errorMessage = nil
        hasNetworkError = false
        hasSearched = true
        logger.info("Searching for movies: \(trimmedQuery)")
        
        searchTask = Task {
            do {
                let searchResults = try await repository.searchMoviesWithPagination(query: trimmedQuery, page: 1)
                
                await MainActor.run {
                    guard !Task.isCancelled else { return }
                    
                    self.movies = searchResults.movies
                    self.totalResults = searchResults.totalResults
                    self.currentPage = searchResults.currentPage
                    self.canLoadMore = searchResults.hasMorePages
                    self.isSearching = false
                    self.logger.info("Found \(searchResults.movies.count) movies for query: \(trimmedQuery), total: \(searchResults.totalResults)")
                }
            } catch {
                await MainActor.run {
                    guard !Task.isCancelled else { return }
                    
                    self.isSearching = false
                    self.handleError(error)
                }
            }
        }
    }
    
    /// Load more movies for pagination
    func loadMoreMovies() {
        guard canLoadMore && !isLoadingMore && !currentSearchQuery.isEmpty else {
            return
        }
        
        let nextPage = currentPage + 1
        isLoadingMore = true
        logger.info("Loading more movies for query: \(self.currentSearchQuery), page: \(nextPage)")
        
        Task {
            do {
                let searchResults = try await repository.searchMoviesWithPagination(query: currentSearchQuery, page: nextPage)
                
                await MainActor.run {
                    // Append new movies to existing list, avoiding duplicates
                    let existingIDs = Set(self.movies.map { $0.imdbID })
                    let newMovies = searchResults.movies.filter { !existingIDs.contains($0.imdbID) }
                    
                    self.movies.append(contentsOf: newMovies)
                    self.currentPage = searchResults.currentPage
                    self.canLoadMore = searchResults.hasMorePages
                    self.isLoadingMore = false
                    self.logger.info("Loaded \(newMovies.count) more movies, total: \(self.movies.count)")
                }
            } catch {
                await MainActor.run {
                    self.isLoadingMore = false
                    self.handleError(error)
                }
            }
        }
    }
    
    /// Clear error message
    func clearError() {
        errorMessage = nil
        hasNetworkError = false
    }
    
    /// Clear search
    func clearSearch() {
        searchTask?.cancel()
        searchText = ""
        hasSearched = false
        hasNetworkError = false
        movies = []
        hasInitialData = false
        
        // Reset pagination state
        currentPage = 1
        totalResults = 0
        canLoadMore = false
        isLoadingMore = false
        currentSearchQuery = ""
        
        loadInitialMovies()
    }
    

    
    // MARK: - Private Methods
    
    // MARK: - Cache Management
    

    
    /// Get MovieEntity for a given Movie (for image caching)
    func getMovieEntity(for movie: Movie) -> MovieEntity? {
        guard let repository = repository as? MovieRepository else { return nil }
        return repository.getMovieEntity(by: movie.imdbID)
    }
    
    /// Determines the appropriate state to show when movies list is empty
    func determineEmptyState() -> AppState {
        // Check if we have any cached data
        let hasCachedData = repository.hasCachedMovies()
        
        // If we have a network error during search, show offline search state
        if hasNetworkError && hasSearched {
            return .offlineSearch
        }
        
        // If we have a network error, show offline state
        if hasNetworkError {
            return .offline
        }
        
        // If we have an error message, it's likely a network error
        if hasError {
            return .networkError
        }
        
        // If no cached data and we've tried to load, assume offline
        if !hasCachedData && hasSearched {
            return .offline
        }
        
        // Default to empty state for search results
        return .empty
    }
    
    /// Handle errors with appropriate user messaging
    private func handleError(_ error: Error) {
        logger.error("Error occurred: \(error.localizedDescription)")
        
        // Handle network errors specifically for offline mode
        if let networkError = error as? NetworkError {
            switch networkError {
            case .noConnection:
                // For network errors during search, clear movies and don't set error message
                // This allows the StateView to show offline state instead of error banner
                hasNetworkError = true
                movies = []
                return
            }
        }
        
        if let apiError = error as? APIClientError {
            switch apiError {
            case .apiKeyNotConfigured:
                errorMessage = "Please configure your OMDb API key to continue."
            case .networkError:
                // For network errors during search, clear movies and don't set error message
                // This allows the StateView to show offline state instead of error banner
                hasNetworkError = true
                movies = []
                return
            case .invalidQuery:
                errorMessage = "Please enter a valid search term."
            case .httpError(let code):
                if code == 429 {
                    errorMessage = "Too many requests. Please try again later."
                } else {
                    errorMessage = "Server error. Showing cached data if available."
                }
            case .apiError(let message):
                if message.contains("Too many results") {
                    errorMessage = "Search term is too broad. Please be more specific (e.g., add year or full title)."
                } else if message.contains("Movie not found") {
                    // For "Movie not found" errors, clear movies and don't set error message
                    // This allows the StateView to show empty state instead of error banner
                    movies = []
                    return
                } else {
                    errorMessage = message
                }
            default:
                errorMessage = apiError.localizedDescription
            }
        } else {
            errorMessage = "Operation failed. Showing cached data if available."
        }
    }
}