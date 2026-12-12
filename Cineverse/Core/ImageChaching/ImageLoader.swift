//
//  ImageLoader.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import UIKit

actor ImageLoader: ImageLoaderProtocol {

    private let cache: any ImageCacheProtocol
    private let session: URLSession
    private var runningTasks: [URL: Task<UIImage, Error>] = [:]

    init(
        cache: any ImageCacheProtocol,
        session: URLSession = .shared
    ) {
        self.cache = cache
        self.session = session
    }

    func loadImage(from url: URL) async throws -> UIImage {
        try Task.checkCancellation()

        if let existingTask = runningTasks[url] {
            return try await existingTask.value
        }

        if url.isFileURL {
            if let cachedImage = await cache.image(for: url) {
                return cachedImage
            }

            guard let data = try? Data(contentsOf: url),
                  let image = UIImage(data: data) else {
                throw ImageLoadingError.invalidImageData
            }

            return image.preparingForDisplay() ?? image
        }

        let task = Task<UIImage, Error> { [cache, session] in
            if let cachedImage = await cache.image(for: url) {
                return cachedImage
            }

            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                throw ImageLoadingError.invalidResponse
            }

            guard let image = UIImage(data: data) else {
                throw ImageLoadingError.invalidImageData
            }

            let decodedImage = image.preparingForDisplay() ?? image
            await cache.insert(decodedImage, data: data, for: url)
            return decodedImage
        }

        runningTasks[url] = task

        defer {
            runningTasks.removeValue(forKey: url)
        }
        return try await task.value
    }
}
