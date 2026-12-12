//
//  MovieSearchResponseDTO.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

nonisolated struct MovieSearchResponseDTO: Codable, Sendable {
    let search: [Search]?
    let totalResults: String?
    let response: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case search = "Search"
        case totalResults = "totalResults"
        case response = "Response"
        case error = "Error"
    }
}

nonisolated struct Search: Codable, Sendable {
    let title: String?
    let year: String?
    let imdbID: String?
    let type: String?
    let poster: String?

    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case imdbID = "imdbID"
        case type = "Type"
        case poster = "Poster"
    }
}
