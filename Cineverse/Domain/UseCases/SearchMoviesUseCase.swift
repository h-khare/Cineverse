//
//  SearchMoviesUseCase.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Executes remote movie search and detail queries via the movie repository.
final class MoviesUseCase {

    // MARK: - Properties
    private let repository: any MovieRepository

    // MARK: - Initialization
    init(repository: any MovieRepository) {
        self.repository = repository
    }

    // MARK: - Execution
    func execute(query: String, page: Int = 1) async throws -> MovieSearchPage {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            return MovieSearchPage(movies: [], totalResults: 0)
        }
        return try await repository.searchMovies(query: trimmedQuery, page: page)
    }

    func getMovieDetailsById(movieId: String) async throws -> MovieDetailEntity {
        try await repository.fetchMovieById(movieId: movieId)
    }
}
