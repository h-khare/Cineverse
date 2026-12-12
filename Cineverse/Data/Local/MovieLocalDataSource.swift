//
//  MovieLocalDataSource.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import CoreData
import Foundation

// MARK: - Protocol

/// Defines offline Core Data persistence operations for saved movies.
protocol MovieLocalDataSource: Sendable {
    func save(_ movie: MovieDetailEntity) async throws
    func delete(id: String) async throws
    func fetchAll() async throws -> [Movie]
    func fetchById(id: String) async throws -> MovieDetailEntity?
    func exists(id: String) async throws -> Bool
}

// MARK: - Core Data Implementation

nonisolated final class CoreDataMovieLocalDataSource: MovieLocalDataSource, @unchecked Sendable {

    // MARK: - Properties
    private let context: NSManagedObjectContext
    private let imageCache: (any ImageCacheProtocol)?
    private let postersDirectoryURL: URL

    // MARK: - Initialization
    init(
        coreDataStack: CoreDataStack,
        imageCache: (any ImageCacheProtocol)? = nil
    ) {
        self.context = coreDataStack.newBackgroundContext()
        self.imageCache = imageCache
        self.postersDirectoryURL = Self.makePostersDirectoryURL()
    }

    init(
        context: NSManagedObjectContext,
        imageCache: (any ImageCacheProtocol)? = nil
    ) {
        self.context = context
        self.imageCache = imageCache
        self.postersDirectoryURL = Self.makePostersDirectoryURL()
    }

    // MARK: - MovieLocalDataSource

    /// Upserts a `FavoriteMovieEntity` record in Core Data and caches its poster image locally for offline access.
    func save(_ movie: MovieDetailEntity) async throws {
        let localPosterFileName = await persistPosterIfNeeded(for: movie)

        try await context.perform {
            do {
                let request = FavoriteMovieEntity.fetchRequest()
                request.predicate = NSPredicate(format: "movieId == %@", movie.id)
                request.fetchLimit = 1

                let entity = try self.context.fetch(request).first
                    ?? FavoriteMovieEntity(context: self.context)

                FavoriteMovieMapper.map(
                    movie,
                    localPosterPath: localPosterFileName,
                    to: entity
                )

                if self.context.hasChanges {
                    try self.context.save()
                }
            } catch {
                self.context.rollback()
                throw error
            }
        }
    }

    /// Deletes matching Core Data favorite records and cleans up any locally persisted poster files.
    func delete(id: String) async throws {
        let posterPathsToRemove: [String] = try await context.perform {
            do {
                let request = FavoriteMovieEntity.fetchRequest()
                request.predicate = NSPredicate(format: "movieId == %@", id)

                let entities = try self.context.fetch(request)
                let posterPaths = entities.compactMap(\.localPosterPath)

                for entity in entities {
                    self.context.delete(entity)
                }

                if self.context.hasChanges {
                    try self.context.save()
                }

                return posterPaths
            } catch {
                self.context.rollback()
                throw error
            }
        }

        for fileName in posterPathsToRemove {
            removePosterFileIfPresent(fileName: fileName)
        }
        removePosterFileIfPresent(fileName: posterFileName(for: id))
    }

    /// Fetches all saved movies sorted newest-first using locally stored poster URLs when available.
    func fetchAll() async throws -> [Movie] {
        try await context.perform {
            let request = FavoriteMovieEntity.fetchRequest()
            request.sortDescriptors = [
                NSSortDescriptor(key: "createAt", ascending: false)
            ]

            let entities = try self.context.fetch(request)
            return entities.compactMap { entity in
                FavoriteMovieMapper.map(
                    entity,
                    resolvedPosterURL: self.resolvedPosterURL(for: entity)
                )
            }
        }
    }

    /// Fetches a single saved movie detail record by IMDb ID from Core Data.
    func fetchById(id: String) async throws -> MovieDetailEntity? {
        try await context.perform {
            let request = FavoriteMovieEntity.fetchRequest()
            request.predicate = NSPredicate(format: "movieId == %@", id)
            request.fetchLimit = 1

            guard let entity = try self.context.fetch(request).first else {
                return nil
            }

            return FavoriteMovieMapper.mapToDetail(
                entity,
                resolvedPosterURL: self.resolvedPosterURL(for: entity)
            )
        }
    }

    /// Checks whether a movie with the given IMDb ID exists in Core Data.
    func exists(id: String) async throws -> Bool {
        try await context.perform {
            let request = FavoriteMovieEntity.fetchRequest()
            request.predicate = NSPredicate(format: "movieId == %@", id)
            request.fetchLimit = 1
            return try self.context.count(for: request) > 0
        }
    }
}

// MARK: - Offline Poster Storage
private extension CoreDataMovieLocalDataSource {

    static func makePostersDirectoryURL() -> URL {
        let appSupportURL = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]
        let directory = appSupportURL.appendingPathComponent(
            "FavoritePosters",
            isDirectory: true
        )
        try? FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory
    }

    func posterFileName(for movieId: String) -> String {
        let sanitized = movieId.replacingOccurrences(of: "/", with: "_")
        return "\(sanitized).img"
    }

    /// Prefers the locally saved offline poster file URL over the remote URL if present on disk.
    func resolvedPosterURL(for entity: FavoriteMovieEntity) -> String? {
        if let localPosterPath = entity.localPosterPath {
            let fileURL = postersDirectoryURL.appendingPathComponent(localPosterPath)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                return fileURL.absoluteString
            }
        }
        return entity.posterURL
    }

    /// Copies the poster from cache or downloads it into Application Support for offline display.
    func persistPosterIfNeeded(for movie: MovieDetailEntity) async -> String? {
        let fileName = posterFileName(for: movie.id)
        let destinationURL = postersDirectoryURL.appendingPathComponent(fileName)

        if FileManager.default.fileExists(atPath: destinationURL.path) {
            return fileName
        }

        guard let posterURLString = movie.posterURL,
              let posterURL = URL(string: posterURLString) else {
            return nil
        }

        if posterURL.isFileURL {
            if let data = try? Data(contentsOf: posterURL) {
                try? data.write(to: destinationURL, options: .atomic)
                return fileName
            }
            return nil
        }

        if let cachedData = await imageCache?.imageData(for: posterURL) {
            do {
                try cachedData.write(to: destinationURL, options: .atomic)
                return fileName
            } catch {
                return nil
            }
        }

        guard let (data, response) = try? await URLSession.shared.data(from: posterURL),
              let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            return nil
        }

        do {
            try data.write(to: destinationURL, options: .atomic)
            return fileName
        } catch {
            return nil
        }
    }

    func removePosterFileIfPresent(fileName: String) {
        guard !fileName.contains("/") else { return }
        let fileURL = postersDirectoryURL.appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
}
