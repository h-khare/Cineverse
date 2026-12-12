//
//  FavoriteMovieMapper.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import CoreData
import Foundation

/// Maps between Core Data `FavoriteMovieEntity` managed objects and domain models.
nonisolated enum FavoriteMovieMapper {

    // MARK: - Domain to Core Data

    /// Populates a Core Data `FavoriteMovieEntity` from a `MovieDetailEntity` and optional local poster path.
    static func map(
        _ movie: MovieDetailEntity,
        localPosterPath: String? = nil,
        to entity: FavoriteMovieEntity
    ) {
        if entity.id == nil {
            entity.id = UUID()
        }
        if entity.createAt == nil {
            entity.createAt = Date()
        }

        entity.movieId = movie.id
        entity.title = movie.title
        entity.year = movie.year
        entity.released = movie.released
        entity.genre = movie.genre
        entity.plot = movie.plot
        entity.posterURL = movie.posterURL
        entity.imdbRating = movie.imdbRating

        if let localPosterPath {
            entity.localPosterPath = localPosterPath
        }
    }

    // MARK: - Core Data to Domain

    /// Maps a Core Data `FavoriteMovieEntity` into a lightweight `Movie` item for grid display.
    static func map(
        _ entity: FavoriteMovieEntity,
        resolvedPosterURL: String? = nil
    ) -> Movie? {
        guard let movieId = entity.movieId, !movieId.isEmpty else {
            return nil
        }

        return Movie(
            id: movieId,
            title: entity.title ?? "",
            year: entity.year ?? "",
            type: "movie",
            posterURL: resolvedPosterURL ?? entity.posterURL
        )
    }

    /// Maps a Core Data `FavoriteMovieEntity` into a full `MovieDetailEntity` for offline detail viewing.
    static func mapToDetail(
        _ entity: FavoriteMovieEntity,
        resolvedPosterURL: String? = nil
    ) -> MovieDetailEntity? {
        guard let movieId = entity.movieId, !movieId.isEmpty else {
            return nil
        }

        return MovieDetailEntity(
            imdbID: movieId,
            title: entity.title ?? "",
            year: entity.year ?? "",
            released: entity.released,
            genre: entity.genre,
            plot: entity.plot,
            posterURL: resolvedPosterURL ?? entity.posterURL,
            imdbRating: entity.imdbRating,
            type: "movie"
        )
    }
}
