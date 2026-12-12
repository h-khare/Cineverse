//
//  MovieDetailViewModel.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation
import Observation

@Observable
final class MovieDetailViewModel {

    // MARK: - State
    var movieDetail: MovieDetailEntity?
    var isLoading: Bool = false
    var errorMessage: String?
    var isSaved: Bool = false

    // MARK: - Properties
    private let movieUseCase: MoviesUseCase
    private let savedMoviesUseCase: SavedMoviesUseCase
    let movieId: String

    // MARK: - Initialization
    init(
        movieUseCase: MoviesUseCase,
        savedMoviesUseCase: SavedMoviesUseCase,
        movieId: String
    ) {
        self.movieUseCase = movieUseCase
        self.savedMoviesUseCase = savedMoviesUseCase
        self.movieId = movieId
    }

    // MARK: - Actions

    /// Loads movie details from Core Data when saved offline, otherwise fetches from the remote API.
    func fetchMovieDetail() async {
        guard !movieId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Invalid movie ID."
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        if let savedDetail = try? await savedMoviesUseCase.fetchById(id: movieId) {
            guard !Task.isCancelled else { return }
            movieDetail = savedDetail
            isSaved = true
            return
        }

        do {
            let detail = try await movieUseCase.getMovieDetailsById(movieId: movieId)
            guard !Task.isCancelled else { return }

            movieDetail = detail
            isSaved = (try? await savedMoviesUseCase.isSaved(id: movieId)) ?? false
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Syncs the saved state with Core Data storage.
    func refreshSavedStatus() async {
        guard !movieId.isEmpty else { return }
        if let saved = try? await savedMoviesUseCase.isSaved(id: movieId) {
            isSaved = saved
        }
    }

    /// Saves or removes the current movie from Core Data offline favorites.
    func toggleSave() async {
        guard let movieDetail else { return }

        do {
            if isSaved {
                try await savedMoviesUseCase.remove(id: movieDetail.id)
                isSaved = false
            } else {
                try await savedMoviesUseCase.save(movieDetail)
                isSaved = true
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
