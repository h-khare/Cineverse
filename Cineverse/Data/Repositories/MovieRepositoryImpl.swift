//
//  MovieRepositoryImpl.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

final class MovieRepositoryImpl: MovieRepository {

    // MARK: - Properties
    private let movieService: any MovieService
    private let localDataSource: any MovieLocalDataSource

    // MARK: - Initialization
    init(
        movieService: any MovieService,
        localDataSource: any MovieLocalDataSource
    ) {
        self.movieService = movieService
        self.localDataSource = localDataSource
    }

    // MARK: - Remote Search
    func searchMovies(query: String, page: Int) async throws -> MovieSearchPage {
        let request = MovieSearchRequestDTO(
            type: "movie",
            page: page,
            search: query
        )

        let response = try await movieService.searchMovie(request: request)
        if response.response?.caseInsensitiveCompare("False") == .orderedSame {
            if response.error == "Movie not found!" {
                return MovieSearchPage(movies: [], totalResults: 0)
            }
            throw NetworkError.apiError(response.error ?? "Unable to fetch movies.")
        }

        let movies = MovieMapper.map(dto: response)
        let totalResults = Int(response.totalResults ?? "") ?? movies.count
        return MovieSearchPage(movies: movies, totalResults: totalResults)
    }

    func fetchMovieById(movieId: String) async throws -> MovieDetailEntity {
        let response = try await movieService.fetchMovieDetailById(movieId: movieId)
        if response.response?.caseInsensitiveCompare("False") == .orderedSame {
            throw NetworkError.apiError(response.error ?? "Movie not found")
        }
        return try MovieMapper.map(response)
    }

    // MARK: - Offline Storage (Core Data)
    func saveMovie(_ movie: MovieDetailEntity) async throws {
        try await localDataSource.save(movie)
    }

    func removeMovie(id: String) async throws {
        try await localDataSource.delete(id: id)
    }

    func fetchSavedMovies() async throws -> [Movie] {
        try await localDataSource.fetchAll()
    }

    func fetchSavedMovie(id: String) async throws -> MovieDetailEntity? {
        try await localDataSource.fetchById(id: id)
    }

    func isMovieSaved(id: String) async throws -> Bool {
        try await localDataSource.exists(id: id)
    }
}
