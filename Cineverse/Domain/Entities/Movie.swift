//
//  Movie.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Domain model representing a movie across search results and offline favorites.
nonisolated struct Movie: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let title: String
    let year: String
    let type: String
    let posterURL: String?

    init(
        id: String,
        title: String,
        year: String,
        type: String,
        posterURL: String?
    ) {
        self.id = id
        self.title = title
        self.year = year
        self.type = type
        self.posterURL = posterURL
    }
}

/// Paginated search response containing the current page's movies and total match count.
nonisolated struct MovieSearchPage: Equatable, Sendable {
    let movies: [Movie]
    let totalResults: Int
}
