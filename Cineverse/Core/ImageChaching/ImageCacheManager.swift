//
//  ImageCacheManager.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import UIKit
import CryptoKit

actor ImageCacheManager: ImageCacheProtocol {

    // MARK: - Properties
    private let memoryLimit: Int
    private let countLimit: Int
    private lazy var memoryCache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.totalCostLimit = memoryLimit
        cache.countLimit = countLimit
        return cache
    }()
    private let fileManager = FileManager.default
    private let diskCacheURL: URL

    // MARK: - Initialization
    init(
        memoryLimit: Int = 50 * 1024 * 1024,
        countLimit: Int = 100
    ) {
        self.memoryLimit = memoryLimit
        self.countLimit = countLimit

        let cachesDirectory = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        )[0]

        diskCacheURL = cachesDirectory.appendingPathComponent(
            "ImageCache",
            isDirectory: true
        )

        try? FileManager.default.createDirectory(
            at: diskCacheURL,
            withIntermediateDirectories: true
        )
    }

    // MARK: - ImageCacheProtocol

    /// Returns a cached image from memory or promotes a decoded disk-cached image back into memory.
    func image(for url: URL) async -> UIImage? {
        if let image = memoryCache.object(forKey: url as NSURL) {
            return image
        }

        let fileURL = cacheFileURL(for: url)
        guard let data = try? Data(contentsOf: fileURL),
              let image = UIImage(data: data) else {
            return nil
        }

        let decodedImage = image.preparingForDisplay() ?? image
        insertIntoMemory(decodedImage, for: url)
        return decodedImage
    }

    /// Reads raw cached image bytes from disk for offline poster persistence.
    func imageData(for url: URL) async -> Data? {
        let fileURL = cacheFileURL(for: url)
        return try? Data(contentsOf: fileURL)
    }

    /// Stores the decoded image in `NSCache` and writes the original encoded bytes atomically to disk.
    func insert(
        _ image: UIImage,
        data: Data,
        for url: URL
    ) async {
        insertIntoMemory(image, for: url)

        let fileURL = cacheFileURL(for: url)
        try? data.write(to: fileURL, options: .atomic)
    }

    /// Removes a cached image entry from both memory and disk storage.
    func removeImage(for url: URL) async {
        memoryCache.removeObject(forKey: url as NSURL)
        try? fileManager.removeItem(at: cacheFileURL(for: url))
    }

    /// Clears all in-memory cached images.
    func clearMemory() async {
        memoryCache.removeAllObjects()
    }

    /// Recreates the disk cache directory to remove all persisted image files.
    func clearDisk() async {
        try? fileManager.removeItem(at: diskCacheURL)
        try? fileManager.createDirectory(
            at: diskCacheURL,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Private Methods

    /// Inserts an image into `NSCache` using its decoded byte cost for accurate memory eviction.
    private func insertIntoMemory(
        _ image: UIImage,
        for url: URL
    ) {
        let cost: Int

        if let cgImage = image.cgImage {
            cost = cgImage.bytesPerRow * cgImage.height
        } else {
            cost = Int(
                image.size.width *
                image.size.height *
                image.scale *
                image.scale * 4
            )
        }

        memoryCache.setObject(
            image,
            forKey: url as NSURL,
            cost: cost
        )
    }

    /// Hashes the URL string with SHA-256 to derive a collision-safe disk cache filename.
    private func cacheFileURL(for url: URL) -> URL {
        let hash = SHA256.hash(data: Data(url.absoluteString.utf8))
        let fileName = hash.map { String(format: "%02x", $0) }.joined()
        return diskCacheURL.appendingPathComponent(fileName)
    }
}
