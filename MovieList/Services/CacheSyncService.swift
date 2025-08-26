//
//  CacheSyncService.swift
//  MovieList
//
//  Created by Andy Saputra on 25/08/25.
//

import Foundation
import Network
import os.log

/// Service responsible for managing cache synchronization and expiration
class CacheSyncService: ObservableObject {
    static let shared = CacheSyncService()
    
    // MARK: - Properties
    private let coreDataManager: CoreDataManager
    private let repository: MovieRepositoryProtocol
    private let logger = Logger(subsystem: "MovieList", category: "CacheSyncService")
    private let networkMonitor = NWPathMonitor()
    private var isNetworkAvailable = false
    private var syncTimer: Timer?
    
    // MARK: - Published Properties
    @Published var isSyncing = false
    @Published var lastSyncDate: Date?
    @Published var cacheStats: (movieCount: Int, detailCount: Int) = (0, 0)
    
    // MARK: - Constants
    private let syncInterval: TimeInterval = 300 // 5 minutes
    private let maxCacheAge: TimeInterval = 86400 // 24 hours
    private let staleCheckInterval: TimeInterval = 3600 // 1 hour
    
    // MARK: - Initialization
    private init(
        coreDataManager: CoreDataManager = CoreDataManager.shared,
        repository: MovieRepositoryProtocol = MovieRepository()
    ) {
        self.coreDataManager = coreDataManager
        self.repository = repository
        
        setupNetworkMonitoring()
        setupPeriodicSync()
        updateCacheStats()
    }
    
    // MARK: - Network Monitoring
    
    private func setupNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            let wasAvailable = self?.isNetworkAvailable ?? false
            self?.isNetworkAvailable = path.status == .satisfied
            
            // If network just became available, trigger sync
            if !wasAvailable && path.status == .satisfied {
                self?.logger.info("Network became available, triggering sync")
                Task {
                    await self?.syncStaleData()
                }
            }
        }
        let queue = DispatchQueue(label: "CacheSyncNetworkMonitor")
        networkMonitor.start(queue: queue)
    }
    
    // MARK: - Periodic Sync Setup
    
    private func setupPeriodicSync() {
        syncTimer = Timer.scheduledTimer(withTimeInterval: syncInterval, repeats: true) { [weak self] _ in
            Task {
                await self?.performPeriodicMaintenance()
            }
        }
    }
    
    // MARK: - Public Methods
    
    /// Manually trigger cache synchronization
    func syncCache() async {
        guard !isSyncing else {
            logger.info("Sync already in progress, skipping")
            return
        }
        
        await MainActor.run {
            isSyncing = true
        }
        
        logger.info("Starting manual cache sync")
        
        await syncStaleData()
        await clearExpiredCache()
        
        await MainActor.run {
            isSyncing = false
            lastSyncDate = Date()
            updateCacheStats()
        }
        
        logger.info("Manual cache sync completed")
    }
    
    /// Get cache statistics
    func updateCacheStats() {
        let stats = coreDataManager.getCacheStats()
        DispatchQueue.main.async {
            self.cacheStats = stats
        }
    }
    
    /// Clear all cache data
    func clearAllCache() {
        logger.info("Clearing all cache data")
        coreDataManager.clearAllCache()
        updateCacheStats()
    }
    
    /// Get cache size information
    func getCacheSizeInfo() -> String {
        let stats = coreDataManager.getCacheStats()
        return "Movies: \(stats.movieCount), Details: \(stats.detailCount)"
    }
    
    // MARK: - Private Methods
    
    /// Perform periodic maintenance tasks
    private func performPeriodicMaintenance() async {
        logger.info("Performing periodic cache maintenance")
        
        // Clear stale cache entries
        await clearStaleCache()
        
        // Sync stale data if network is available
        if isNetworkAvailable {
            await syncStaleData()
        }
        
        // Update cache statistics
        await MainActor.run {
            updateCacheStats()
        }
    }
    
    /// Clear stale cache entries
    private func clearStaleCache() async {
        logger.info("Clearing stale cache entries")
        coreDataManager.clearStaleCache()
    }
    
    /// Clear expired cache entries (older than maxCacheAge)
    private func clearExpiredCache() async {
        logger.info("Clearing expired cache entries")
        
        let allMovies = coreDataManager.fetchAllMovies()
        let expiredMovies = allMovies.filter { movie in
            guard let lastUpdated = movie.lastUpdated else { return true }
            return Date().timeIntervalSince(lastUpdated) > maxCacheAge
        }
        
        for movie in expiredMovies {
            if let imdbID = movie.imdbID {
                coreDataManager.deleteMovie(by: imdbID)
                coreDataManager.deleteMovieDetail(by: imdbID)
            }
        }
        
        logger.info("Cleared \(expiredMovies.count) expired cache entries")
    }
    
    /// Sync stale data with fresh API data
    private func syncStaleData() async {
        guard isNetworkAvailable else {
            logger.info("Network not available, skipping stale data sync")
            return
        }
        
        logger.info("Syncing stale data with API")
        
        let allMovies = coreDataManager.fetchAllMovies()
        let staleMovies = allMovies.filter { $0.isStale }
        
        logger.info("Found \(staleMovies.count) stale movies to sync")
        
        // Limit concurrent syncs to avoid overwhelming the API
        let batchSize = 5
        let batches = staleMovies.chunked(into: batchSize)
        
        for batch in batches {
            await syncMovieBatch(batch)
            
            // Add delay between batches to respect API rate limits
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        }
        
        logger.info("Completed syncing stale data")
    }
    
    /// Sync a batch of movies
    private func syncMovieBatch(_ movies: [MovieEntity]) async {
        await withTaskGroup(of: Void.self) { group in
            for movie in movies {
                group.addTask { [weak self] in
                    await self?.syncSingleMovie(movie)
                }
            }
        }
    }
    
    /// Sync a single movie with fresh API data
    private func syncSingleMovie(_ movieEntity: MovieEntity) async {
        guard let imdbID = movieEntity.imdbID else { return }
        
        do {
            // Try to get fresh movie detail
            if let repository = repository as? MovieRepository {
                let freshDetail = try await repository.getMovieDetail(imdbID: imdbID)
                logger.debug("Synced fresh data for movie: \(imdbID)")
            }
        } catch {
            logger.error("Failed to sync movie \(imdbID): \(error.localizedDescription)")
        }
    }
    
    // MARK: - Deinitializer
    
    deinit {
        syncTimer?.invalidate()
        networkMonitor.cancel()
    }
}

// MARK: - Array Extension for Chunking

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}