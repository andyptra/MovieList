//
//  MovieRepository.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import CoreData
import os.log
import Network

// MARK: - Movie Repository Protocol
protocol MovieRepositoryProtocol {
    func searchMovies(query: String, page: Int) async throws -> [Movie]
    func searchMoviesWithPagination(query: String, page: Int) async throws -> SearchResultsWithPagination
    func getMovieDetail(imdbID: String) async throws -> MovieDetail
    func getCachedMovies() async throws -> [Movie]
    func loadInitialMovies() async throws -> [Movie]
    func clearCache()
    func clearStaleCache()
    func hasCachedMovies() -> Bool
}

// MARK: - Movie Repository Implementation
final class MovieRepository: MovieRepositoryProtocol {
    
    // MARK: - Properties
    private let apiClient: APIClientProtocol
    private let persistenceController: PersistenceController
    private let coreDataManager: CoreDataManager
    private let logger = Logger(subsystem: "MovieList", category: "MovieRepository")
    private let networkMonitor = NWPathMonitor()
    private var isNetworkAvailable = true
    
    // MARK: - Initialization
    init(
        apiClient: APIClientProtocol = APIClient(),
        persistenceController: PersistenceController = PersistenceController.shared,
        coreDataManager: CoreDataManager = CoreDataManager.shared
    ) {
        self.apiClient = apiClient
        self.persistenceController = persistenceController
        self.coreDataManager = coreDataManager
        
        setupNetworkMonitoring()
    }
    
    // MARK: - Network Monitoring
    
    private func setupNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            self?.isNetworkAvailable = path.status == .satisfied
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        networkMonitor.start(queue: queue)
    }
    
    // MARK: - Public Methods
    
    /// Search movies by query with read-through cache strategy
    func searchMovies(query: String, page: Int = 1) async throws -> [Movie] {
        logger.info("Searching movies for query: \(query), page: \(page)")
        
        // First, try to get cached results
        let cachedMovies = coreDataManager.fetchMovies(searchTerm: query)
        let cachedResults = cachedMovies.map { $0.toMovie() }
        
        // If we have cached results and no network, return cached data
        if !cachedResults.isEmpty && !isNetworkAvailable {
            logger.info("Returning \(cachedResults.count) cached results (offline mode)")
            return cachedResults
        }
        
        // If we have network, try to fetch fresh data
        if isNetworkAvailable {
            do {
                let searchResults = try await apiClient.searchMovies(query: query, page: page)
                logger.info("Found \(searchResults.count) search results from API")
                
                // Cache the new results
                coreDataManager.saveMovies(searchResults)
                
                // Preload images in background
                Task {
                    await preloadMovieImages(searchResults)
                }
                
                return searchResults
            } catch {
                logger.error("API search failed: \(error.localizedDescription)")
                
                // If API fails but we have cached data, return it
                if !cachedResults.isEmpty {
                    logger.info("Returning \(cachedResults.count) cached results (API fallback)")
                    return cachedResults
                }
                
                throw error
            }
        }
        
        // Return cached results if available
        if !cachedResults.isEmpty {
            logger.info("Returning \(cachedResults.count) cached results")
            return cachedResults
        }
        
        // No cached data and no network
        throw NetworkError.noConnection
    }
    
    /// Search movies with pagination information
    func searchMoviesWithPagination(query: String, page: Int = 1) async throws -> SearchResultsWithPagination {
        logger.info("Searching movies with pagination for query: \(query), page: \(page)")
        
        // For pagination, we need fresh data from API
        guard isNetworkAvailable else {
            // If offline, return cached data for first page only
            if page == 1 {
                let cachedMovies = coreDataManager.fetchMovies(searchTerm: query)
                let cachedResults = cachedMovies.map { $0.toMovie() }
                return SearchResultsWithPagination(
                    movies: cachedResults,
                    totalResults: cachedResults.count,
                    currentPage: 1
                )
            } else {
                throw NetworkError.noConnection
            }
        }
        
        do {
            let searchResponse = try await apiClient.searchMoviesWithResponse(query: query, page: page)
            
            // Convert search results to movies and remove duplicates
            let movies = searchResponse.search?.map { $0.toMovie() } ?? []
            
            // Remove duplicates based on imdbID
            var uniqueMovies: [Movie] = []
            var seenIDs: Set<String> = []
            
            for movie in movies {
                if !seenIDs.contains(movie.imdbID) {
                    seenIDs.insert(movie.imdbID)
                    uniqueMovies.append(movie)
                }
            }
            
            // Parse totalResults
            let totalResults = Int(searchResponse.totalResults ?? "0") ?? 0
            
            // Cache the new results for all pages to enable image caching
            coreDataManager.saveMovies(uniqueMovies)
            
            // Preload images in background
            Task {
                await preloadMovieImages(uniqueMovies)
            }
            
            logger.info("Found \(uniqueMovies.count) movies for query: \(query), page: \(page), total: \(totalResults)")
            
            return SearchResultsWithPagination(
                movies: uniqueMovies,
                totalResults: totalResults,
                currentPage: page
            )
        } catch {
            logger.error("API search with pagination failed: \(error.localizedDescription)")
            
            // If API fails and it's the first page, try to return cached data
            if page == 1 {
                let cachedMovies = coreDataManager.fetchMovies(searchTerm: query)
                let cachedResults = cachedMovies.map { $0.toMovie() }
                if !cachedResults.isEmpty {
                    logger.info("Returning \(cachedResults.count) cached results (API fallback)")
                    return SearchResultsWithPagination(
                        movies: cachedResults,
                        totalResults: cachedResults.count,
                        currentPage: 1
                    )
                }
            }
            
            throw error
        }
    }
    
    /// Get cached movies from Core Data
    func getCachedMovies() async throws -> [Movie] {
        logger.info("Fetching all cached movies")
        
        let cachedMovies = coreDataManager.fetchAllMovies()
        let movies = cachedMovies.map { $0.toMovie() }
        
        logger.info("Found \(movies.count) cached movies")
        return movies
    }
    
    /// Get movie detail with read-through cache strategy
    func getMovieDetail(imdbID: String) async throws -> MovieDetail {
        logger.info("Fetching movie detail for: \(imdbID)")
        
        // First, check cache
        if let cachedDetail = coreDataManager.fetchMovieDetail(by: imdbID) {
            let movieDetail = cachedDetail.toMovieDetail()
            
            // If cached data is fresh or no network, return it
            if !cachedDetail.isStale || !isNetworkAvailable {
                logger.info("Returning cached detail for: \(imdbID)")
                return movieDetail
            }
        }
        
        // If we have network, try to fetch fresh data
        if isNetworkAvailable {
            do {
                let movieDetail = try await apiClient.fetchMovieDetail(imdbID: imdbID)
                logger.info("Fetched fresh detail from API for: \(imdbID)")
                
                // Cache the new detail
                coreDataManager.saveMovieDetail(movieDetail)
                
                // Preload poster image in background
                Task {
                    await preloadMovieDetailImage(movieDetail)
                }
                
                return movieDetail
            } catch {
                logger.error("API detail fetch failed: \(error.localizedDescription)")
                
                // If API fails but we have cached data, return it
                if let cachedDetail = coreDataManager.fetchMovieDetail(by: imdbID) {
                    logger.info("Returning cached detail (API fallback) for: \(imdbID)")
                    return cachedDetail.toMovieDetail()
                }
                
                throw error
            }
        }
        
        // Check cache one more time for offline mode
        if let cachedDetail = coreDataManager.fetchMovieDetail(by: imdbID) {
            logger.info("Returning cached detail (offline mode) for: \(imdbID)")
            return cachedDetail.toMovieDetail()
        }
        
        // No cached data and no network
        throw NetworkError.noConnection
    }
    
    // MARK: - Cache Management
    
    /// Load initial popular movies and cache them
    func loadInitialMovies() async throws -> [Movie] {
        logger.info("Loading initial popular movies")
        
        // First, try to get cached movies
        let cachedMovies = try await getCachedMovies()
        
        // If we have cached data and no network, return it
        if !cachedMovies.isEmpty && !isNetworkAvailable {
            logger.info("Returning \(cachedMovies.count) cached initial movies (offline)")
            return cachedMovies
        }
        
        // If we have network, try to fetch popular movies
        if isNetworkAvailable {
            do {
                // Search for popular movies (using a common search term)
                let popularMovies = try await apiClient.searchMovies(query: "movie", page: 1)
                logger.info("Loaded \(popularMovies.count) initial movies from API")
                
                // Cache the results
                coreDataManager.saveMovies(popularMovies)
                
                return popularMovies
            } catch {
                logger.error("Failed to load initial movies from API: \(error.localizedDescription)")
                
                // If API fails but we have cached data, return it
                if !cachedMovies.isEmpty {
                    logger.info("Returning \(cachedMovies.count) cached initial movies (API fallback)")
                    return cachedMovies
                }
                
                throw error
            }
        }
        
        // Return cached data if available
        if !cachedMovies.isEmpty {
            logger.info("Returning \(cachedMovies.count) cached initial movies")
            return cachedMovies
        }
        
        // No data available
        throw NetworkError.noConnection
    }
    
    /// Clear cache
    func clearCache() {
        logger.info("Clearing all cache")
        coreDataManager.clearAllCache()
    }
    
    /// Clear stale cache entries
    func clearStaleCache() {
        logger.info("Clearing stale cache entries")
        coreDataManager.clearStaleCache()
    }
    
    /// Get MovieDetailEntity for a given IMDb ID (for image caching)
    func getMovieDetailEntity(by imdbID: String) -> MovieDetailEntity? {
        return coreDataManager.fetchMovieDetail(by: imdbID)
    }
    
    /// Get MovieEntity for a given IMDb ID (for image caching)
    func getMovieEntity(by imdbID: String) -> MovieEntity? {
        return coreDataManager.fetchMovieEntity(by: imdbID)
    }
    
    func hasCachedMovies() -> Bool {
        return coreDataManager.hasCachedMovies()
    }
    
    // MARK: - Image Preloading
    
    /// Preload images for a list of movies
    private func preloadMovieImages(_ movies: [Movie]) async {
        await withTaskGroup(of: Void.self) { group in
            for movie in movies {
                group.addTask {
                    if let movieEntity = self.coreDataManager.fetchMovieEntity(by: movie.imdbID) {
                        await movieEntity.preloadImage()
                    }
                }
            }
        }
    }
    
    /// Preload poster image for movie detail
    private func preloadMovieDetailImage(_ movieDetail: MovieDetail) async {
        if let detailEntity = coreDataManager.fetchMovieDetail(by: movieDetail.imdbID) {
            await detailEntity.preloadPosterImage()
        }
    }
}

// MARK: - Network Error
enum NetworkError: Error, LocalizedError {
    case noConnection
    
    var errorDescription: String? {
        switch self {
        case .noConnection:
            return "No internet connection available"
        }
    }
}