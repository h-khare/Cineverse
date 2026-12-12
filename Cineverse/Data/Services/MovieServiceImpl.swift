//
//  MovieServiceImpl.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

final class MovieServiceImpl: MovieService {

    // MARK: - Properties
    private let networkManager: any NetworkService

    // MARK: - Initialization
    init(networkManager: any NetworkService) {
        self.networkManager = networkManager
    }

    // MARK: - MovieService
    func searchMovie(request: MovieSearchRequestDTO) async throws -> MovieSearchResponseDTO {
        try await networkManager.request(
            endpoint: MovieEndpoint.search(request),
            responseModel: MovieSearchResponseDTO.self
        )
    }

    func fetchMovieDetailById(movieId: String) async throws -> MovieDetailResponseDTO {
        try await networkManager.request(
            endpoint: MovieEndpoint.detail(movieId: movieId),
            responseModel: MovieDetailResponseDTO.self
        )
    }
}
