//
//  HomeView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct HomeView: View {

    // MARK: - Properties
    @Bindable var viewModel: HomeViewModel
    @FocusState private var isSearchFocused: Bool

    // MARK: - Body
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
                .onTapGesture {
                    dismissKeyboard()
                }

            VStack(spacing: 16) {
                header
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissKeyboard()
                    }

                searchBar

                resultsContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            dismissKeyboard()
                        }
                    )
            }
        }
        .onChange(of: viewModel.searchQuery) { _, _ in
            viewModel.onSearchQueryChanged()
        }
    }
}

// MARK: - Subviews
private extension HomeView {

    func dismissKeyboard() {
        if isSearchFocused {
            isSearchFocused = false
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            AppText("Cineverse", style: .headlineLarge, color: .appPrimary)
            AppText("Find your next favorite.", style: .headlineSmall)
            AppText("Explore movies and save what you love.", style: .bodyMedium)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
    }

    var searchBar: some View {
        SearchBarView(search: $viewModel.searchQuery, isFocused: $isSearchFocused) {
            Task {
                await viewModel.searchMovies()
            }
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    var resultsContent: some View {
        if viewModel.isLoading && viewModel.movies.isEmpty {
            VStack {
                Spacer()
                ProgressView()
                    .tint(.appPrimaryText)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorMessage = viewModel.errorMessage, viewModel.movies.isEmpty {
            statePlaceholder(
                systemImage: "exclamationmark.triangle",
                title: "Something went wrong",
                subtitle: errorMessage,
                actionTitle: "Try Again"
            ) {
                Task {
                    await viewModel.searchMovies()
                }
            }
        } else if !viewModel.hasActiveQuery {
            statePlaceholder(
                systemImage: "film",
                title: "Search Movies",
                subtitle: "Type a movie title above to browse results."
            )
        } else if viewModel.movies.isEmpty {
            statePlaceholder(
                systemImage: "magnifyingglass",
                title: "No Results",
                subtitle: "Try searching with a different movie title."
            )
        } else {
            MovieGridView(
                movies: viewModel.movies,
                isLoadingMore: viewModel.isLoadingMore,
                onLoadMore: { movie in
                    viewModel.loadMoreMoviesIfNeeded(currentMovie: movie)
                }
            )
        }
    }

    func statePlaceholder(
        systemImage: String,
        title: String,
        subtitle: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) -> some View {
        VStack(spacing: 10) {
            Spacer()

            Image(systemName: systemImage)
                .font(.system(size: 36))
                .foregroundStyle(.appPrimaryText.opacity(0.6))

            AppText(title, style: .titleMedium, alignment: .center)

            AppText(
                subtitle,
                style: .bodyMedium,
                color: .appPrimaryText.opacity(0.7),
                alignment: .center
            )
            .padding(.horizontal, 32)

            if let actionTitle, let action {
                AppText(actionTitle, style: .buttonMedium, color: .appPrimary, action: action)
                    .padding(.top, 6)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    HomeView(viewModel: DIContainer().makeHomeViewModel())
}
