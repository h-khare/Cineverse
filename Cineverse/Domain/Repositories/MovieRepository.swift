//
//  MovieRepository.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Contract for remote movie queries and offline Core Data persistence.
protocol MovieRepository {
    func searchMovies(query: String, page: Int) async throws -> MovieSearchPage
    func fetchMovieById(movieId: String) async throws -> MovieDetailEntity
    func saveMovie(_ movie: MovieDetailEntity) async throws
    func removeMovie(id: String) async throws
    func fetchSavedMovies() async throws -> [Movie]
    func fetchSavedMovie(id: String) async throws -> MovieDetailEntity?
    func isMovieSaved(id: String) async throws -> Bool
}
