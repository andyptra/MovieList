//
//  ImageCacheService.swift
//  MovieList
//
//  Created by Assistant on 2025-01-15.
//

import Foundation
import UIKit

class ImageCacheService {
    static let shared = ImageCacheService()
    
    private let urlSession: URLSession
    private let memoryCache = NSCache<NSString, UIImage>()
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.urlSession = URLSession(configuration: config)
        
        // Configure memory cache
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    /// Downloads an image from URL and returns base64 encoded string
    func downloadImageAsBase64(from urlString: String) async -> String? {
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return nil
        }
        
        // Check memory cache first
        let cacheKey = NSString(string: urlString)
        if let cachedImage = memoryCache.object(forKey: cacheKey) {
            return imageToBase64(cachedImage)
        }
        
        do {
            let (data, response) = try await urlSession.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("Invalid response for URL: \(urlString)")
                return nil
            }
            
            guard let image = UIImage(data: data) else {
                print("Failed to create image from data for URL: \(urlString)")
                return nil
            }
            
            // Cache in memory
            memoryCache.setObject(image, forKey: cacheKey)
            
            return imageToBase64(image)
            
        } catch {
            print("Failed to download image from \(urlString): \(error)")
            return nil
        }
    }
    
    /// Converts UIImage to base64 string
    private func imageToBase64(_ image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        return imageData.base64EncodedString()
    }
    
    /// Converts base64 string to UIImage
    func base64ToImage(_ base64String: String) -> UIImage? {
        guard let imageData = Data(base64Encoded: base64String) else {
            return nil
        }
        return UIImage(data: imageData)
    }
    
    
}