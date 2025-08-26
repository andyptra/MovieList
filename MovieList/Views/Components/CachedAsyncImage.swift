//
//  CachedAsyncImage.swift
//  MovieList
//
//  Created by Assistant on 2025-01-15.
//

import SwiftUI

struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: String?
    let movieEntity: MovieEntity?
    let movieDetailEntity: MovieDetailEntity?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder
    
    @State private var image: UIImage?
    @State private var isLoading = false
    
    init(
        url: String?,
        movieEntity: MovieEntity? = nil,
        movieDetailEntity: MovieDetailEntity? = nil,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.movieEntity = movieEntity
        self.movieDetailEntity = movieDetailEntity
        self.content = content
        self.placeholder = placeholder
    }
    
    var body: some View {
        Group {
            if let image = image {
                content(Image(uiImage: image))
            } else if isLoading {
                placeholder()
                    .overlay(
                        ProgressView()
                            .scaleEffect(0.8)
                    )
            } else {
                // Show default image when no poster is available
                content(Image("defaultImage"))
            }
        }
        .onAppear {
            loadImage()
        }
        .onChange(of: url) { _ in
            loadImage()
        }
    }
    
    private func loadImage() {
        // Reset state
        image = nil
        
        // Check for cached image first
        if let cachedImage = getCachedImage() {
            image = cachedImage
            return
        }
        
        // If no cached image and no URL, show placeholder
        guard let url = url, !url.isEmpty, url != "N/A" else {
            return
        }
        
        // Load image asynchronously
        isLoading = true
        Task {
            let loadedImage = await loadImageFromEntity()
            
            await MainActor.run {
                self.image = loadedImage
                self.isLoading = false
            }
        }
    }
    
    private func getCachedImage() -> UIImage? {
        if let movieEntity = movieEntity {
            return movieEntity.getCachedImageSync()
        } else if let movieDetailEntity = movieDetailEntity {
            return movieDetailEntity.getCachedPosterImageSync()
        }
        return nil
    }
    
    private func loadImageFromEntity() async -> UIImage? {
        if let movieEntity = movieEntity {
            return await movieEntity.getCachedImage()
        } else if let movieDetailEntity = movieDetailEntity {
            return await movieDetailEntity.getCachedPosterImage()
        } else if let url = url, !url.isEmpty, url != "N/A" {
            // Fallback: load image directly from URL when no entity is available
            if let base64Data = await ImageCacheService.shared.downloadImageAsBase64(from: url) {
                return ImageCacheService.shared.base64ToImage(base64Data)
            }
        }
        return nil
    }
}

// MARK: - Convenience Initializers

extension CachedAsyncImage where Content == Image, Placeholder == Color {
    init(
        url: String?,
        movieEntity: MovieEntity? = nil,
        movieDetailEntity: MovieDetailEntity? = nil
    ) {
        self.init(
            url: url,
            movieEntity: movieEntity,
            movieDetailEntity: movieDetailEntity,
            content: { $0 },
            placeholder: { Color.clear }
        )
    }
}

extension CachedAsyncImage where Placeholder == Color {
    init(
        url: String?,
        movieEntity: MovieEntity? = nil,
        movieDetailEntity: MovieDetailEntity? = nil,
        @ViewBuilder content: @escaping (Image) -> Content
    ) {
        self.init(
            url: url,
            movieEntity: movieEntity,
            movieDetailEntity: movieDetailEntity,
            content: content,
            placeholder: { Color.clear }
        )
    }
}

extension CachedAsyncImage where Content == Image {
    init(
        url: String?,
        movieEntity: MovieEntity? = nil,
        movieDetailEntity: MovieDetailEntity? = nil,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.init(
            url: url,
            movieEntity: movieEntity,
            movieDetailEntity: movieDetailEntity,
            content: { $0 },
            placeholder: placeholder
        )
    }
}