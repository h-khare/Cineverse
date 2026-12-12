//
//  MovieMapper.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Maps OMDb API DTOs into domain movie models.
nonisolated enum MovieMapper {

    // MARK: - Mapping
    static func map(dto: MovieSearchResponseDTO) -> [Movie] {
        guard let items = dto.search else { return [] }
        return items.compactMap { item in
            guard let id = item.imdbID, !id.isEmpty else { return nil }
            return Movie(
                id: id,
                title: item.title ?? "",
                year: item.year ?? "",
                type: item.type ?? "",
                posterURL: normalized(item.poster)
            )
        }
    }

    static func map(_ dto: MovieDetailResponseDTO) throws -> MovieDetailEntity {
        guard dto.response == "True",
              let imdbID = normalized(dto.imdbID),
              let title = normalized(dto.title),
              let year = normalized(dto.year) else {
            throw NetworkError.invalidResponse
        }

        return MovieDetailEntity(
            imdbID: imdbID,
            title: title,
            year: year,
            released: normalized(dto.released),
            genre: normalized(dto.genre),
            plot: normalized(dto.plot),
            posterURL: normalized(dto.poster),
            imdbRating: normalized(dto.imdbRating),
            type: normalized(dto.type)
        )
    }

    private static func normalized(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              trimmed != "N/A" else {
            return nil
        }
        return trimmed
    }
}
