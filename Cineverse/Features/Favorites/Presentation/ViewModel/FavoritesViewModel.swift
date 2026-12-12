//
//  FavoritesViewModel.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation
import Observation

@Observable
final class FavoritesViewModel {

    // MARK: - State
    var savedMovies: [Movie] = []
    var searchQuery: String = ""
    var isLoading: Bool = false
    var errorMessage: String?

    var filteredMovies: [Movie] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return savedMovies }

        return savedMovies.filter { movie in
            movie.title.localizedCaseInsensitiveContains(query) ||
            movie.year.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Dependencies
    private let savedMoviesUseCase: SavedMoviesUseCase

    // MARK: - Initialization
    init(savedMoviesUseCase: SavedMoviesUseCase) {
        self.savedMoviesUseCase = savedMoviesUseCase
    }

    // MARK: - Actions

    /// Loads saved offline movies from Core Data storage.
    func loadSavedMovies() async {
        let shouldShowLoader = savedMovies.isEmpty
        if shouldShowLoader {
            isLoading = true
        }
        errorMessage = nil
        defer { isLoading = false }

        do {
            savedMovies = try await savedMoviesUseCase.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Removes a movie from Core Data and updates the local favorites list.
    func removeMovie(id: String) async {
        do {
            try await savedMoviesUseCase.remove(id: id)
            savedMovies.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
