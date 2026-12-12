//
//  HomeService.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

protocol MovieService {
    func searchMovie(request: MovieSearchRequestDTO) async throws -> MovieSearchResponseDTO
    func fetchMovieDetailById(movieId: String) async throws -> MovieDetailResponseDTO
}
