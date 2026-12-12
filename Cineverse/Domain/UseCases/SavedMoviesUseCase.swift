//
//  SavedMoviesUseCase.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Manages offline saved movies backed by local persistence.
final class SavedMoviesUseCase {

    // MARK: - Properties
    private let repository: any MovieRepository

    // MARK: - Initialization
    init(repository: any MovieRepository) {
        self.repository = repository
    }

    // MARK: - Execution
    func fetchAll() async throws -> [Movie] {
        try await repository.fetchSavedMovies()
    }

    func fetchById(id: String) async throws -> MovieDetailEntity? {
        try await repository.fetchSavedMovie(id: id)
    }

    func save(_ movie: MovieDetailEntity) async throws {
        try await repository.saveMovie(movie)
    }

    func remove(id: String) async throws {
        try await repository.removeMovie(id: id)
    }

    func isSaved(id: String) async throws -> Bool {
        try await repository.isMovieSaved(id: id)
    }
}
