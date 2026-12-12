//
//  FavoritesView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct FavoritesView: View {

    // MARK: - Properties
    @Bindable var viewModel: FavoritesViewModel
    @FocusState private var isSearchFocused: Bool

    // MARK: - Body
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
                .onTapGesture {
                    dismissKeyboard()
                }

            VStack(alignment: .leading, spacing: 16) {
                header
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissKeyboard()
                    }

                searchBar

                contentView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            dismissKeyboard()
                        }
                    )
            }
        }
        .task {
            await viewModel.loadSavedMovies()
        }
    }
}

// MARK: - Subviews
private extension FavoritesView {

    func dismissKeyboard() {
        if isSearchFocused {
            isSearchFocused = false
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            AppText("Saved Movies", style: .headlineLarge, color: .appPrimary)
            AppText("Your offline movies will appear here.", style: .bodyMedium)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
    }

    var searchBar: some View {
        SearchBarView(
            search: $viewModel.searchQuery,
            placeholder: "Search saved movies...",
            isFocused: $isSearchFocused
        ) {
            dismissKeyboard()
        }
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    var contentView: some View {
        if viewModel.isLoading && viewModel.savedMovies.isEmpty {
            VStack {
                Spacer()
                ProgressView()
                    .tint(.appPrimaryText)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorMessage = viewModel.errorMessage, viewModel.savedMovies.isEmpty {
            statePlaceholder(
                systemImage: "exclamationmark.triangle",
                title: "Unable to Load Favorites",
                subtitle: errorMessage,
                actionTitle: "Try Again"
            ) {
                Task {
                    await viewModel.loadSavedMovies()
                }
            }
        } else if viewModel.savedMovies.isEmpty {
            statePlaceholder(
                systemImage: "heart.slash",
                title: "No Saved Movies",
                subtitle: "Tap the heart icon on any movie to save it for offline viewing."
            )
        } else if viewModel.filteredMovies.isEmpty {
            statePlaceholder(
                systemImage: "magnifyingglass",
                title: "No Matching Movies",
                subtitle: "No saved movies matched \"\(viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines))\"."
            )
        } else {
            MovieGridView(
                movies: viewModel.filteredMovies,
                onRemoveMovie: { movie in
                    Task {
                        await viewModel.removeMovie(id: movie.id)
                    }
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
    FavoritesView(viewModel: DIContainer().makeFavoritesViewModel())
}
