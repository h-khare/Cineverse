//
//  HomeViewModel.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation
import Observation

@Observable
final class HomeViewModel {

    // MARK: - State
    var searchQuery: String = ""
    var movies: [Movie] = []
    var isLoading: Bool = false
    var isLoadingMore: Bool = false
    var errorMessage: String?
    var offlineTriggerCount: Int = 0

    var hasActiveQuery: Bool {
        !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var canLoadMore: Bool {
        !hasReachedEnd && !isLoading && !isLoadingMore && movies.count < totalResults
    }

    // MARK: - Dependencies
    private let moviesUseCase: MoviesUseCase
    private var currentPage: Int = 1
    private var totalResults: Int = 0
    private var activeQuery: String = ""
    private var hasReachedEnd: Bool = false
    private var searchTask: Task<Void, Never>?
    private var paginationTask: Task<Void, Never>?

    // MARK: - Initialization
    init(moviesUseCase: MoviesUseCase) {
        self.moviesUseCase = moviesUseCase
    }

    // MARK: - Actions

    /// Debounces query changes and cancels any active search or pagination tasks.
    func onSearchQueryChanged() {
        searchTask?.cancel()
        paginationTask?.cancel()

        guard hasActiveQuery else {
            resetSearchState()
            return
        }

        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await searchMovies()
        }
    }

    /// Loads page 1 for the current search query and resets pagination state.
    func searchMovies() async {
        paginationTask?.cancel()

        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            resetSearchState()
            return
        }

        activeQuery = trimmedQuery
        currentPage = 1
        totalResults = 0
        hasReachedEnd = false
        isLoadingMore = false
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let pageResult = try await moviesUseCase.execute(query: trimmedQuery, page: 1)
            guard !Task.isCancelled, trimmedQuery == activeQuery else { return }

            let uniqueMovies = deduplicate(pageResult.movies)
            movies = uniqueMovies
            totalResults = pageResult.totalResults
            currentPage = 1
            hasReachedEnd = uniqueMovies.isEmpty || uniqueMovies.count >= totalResults
        } catch is CancellationError {
            return
        } catch let error as NetworkError {
            if case .noInternetConnection = error {
                offlineTriggerCount += 1
            }
            errorMessage = error.localizedDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Appends the next search page when scrolling near the bottom until `totalResults` is reached.
    func loadMoreMoviesIfNeeded(currentMovie: Movie) {
        guard canLoadMore,
              let index = movies.firstIndex(where: { $0.id == currentMovie.id }),
              index >= max(movies.count - 2, 0) else {
            return
        }

        let requestedQuery = activeQuery
        let nextPage = currentPage + 1
        isLoadingMore = true

        paginationTask = Task {
            defer {
                if requestedQuery == activeQuery {
                    isLoadingMore = false
                }
            }

            do {
                let pageResult = try await moviesUseCase.execute(query: requestedQuery, page: nextPage)
                guard !Task.isCancelled, requestedQuery == activeQuery else { return }

                let existingIDs = Set(movies.map(\.id))
                let newMovies = deduplicate(pageResult.movies).filter { !existingIDs.contains($0.id) }

                if newMovies.isEmpty {
                    hasReachedEnd = true
                } else {
                    movies.append(contentsOf: newMovies)
                    currentPage = nextPage
                    totalResults = max(totalResults, pageResult.totalResults)
                    hasReachedEnd = movies.count >= totalResults
                }
            } catch is CancellationError {
                return
            } catch let error as NetworkError {
                if case .noInternetConnection = error {
                    offlineTriggerCount += 1
                }
            } catch {
                return
            }
        }
    }

    // MARK: - Private Methods
    private func resetSearchState() {
        movies = []
        errorMessage = nil
        isLoading = false
        isLoadingMore = false
        currentPage = 1
        totalResults = 0
        activeQuery = ""
        hasReachedEnd = false
    }

    private func deduplicate(_ items: [Movie]) -> [Movie] {
        var seenIDs = Set<String>()
        return items.filter { seenIDs.insert($0.id).inserted }
    }
}
