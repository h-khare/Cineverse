//
//  MovieSearchRequestDTO.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

nonisolated struct MovieSearchRequestDTO: Encodable, Sendable {
    let type: String
    let page: Int
    let search: String
}
