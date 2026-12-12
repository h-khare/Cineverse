//
//  MovieDetailEntity.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

nonisolated struct MovieDetailEntity: Identifiable, Equatable, Sendable {
    let imdbID: String
    let title: String
    let year: String
    let released: String?
    let genre: String?
    let plot: String?
    let posterURL: String?
    let imdbRating: String?
    let type: String?

    var id: String { imdbID }
}
