//
//  MovieDetailResponseDTO.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

nonisolated struct MovieDetailResponseDTO: Codable, Sendable {
    let title: String?
    let year: String?
    let released: String?
    let genre: String?
    let plot: String?
    let poster: String?
    let imdbRating: String?
    let imdbID: String?
    let type: String?
    let response: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case title = "Title"
        case year = "Year"
        case released = "Released"
        case genre = "Genre"
        case plot = "Plot"
        case poster = "Poster"
        case imdbRating = "imdbRating"
        case imdbID = "imdbID"
        case type = "Type"
        case response = "Response"
        case error = "Error"
    }
}
