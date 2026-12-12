//
//  MovieGridView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct MovieGridView: View {

    // MARK: - Environment
    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass

    // MARK: - Properties
    let movies: [Movie]
    var isLoadingMore: Bool = false
    var onLoadMore: ((Movie) -> Void)? = nil
    var onRemoveMovie: ((Movie) -> Void)? = nil

    private var gridColumns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 16, alignment: .top),
            count: horizontalSizeClass == .regular ? 3 : 2
        )
    }

    // MARK: - Body
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                LazyVGrid(
                    columns: gridColumns,
                    alignment: .center,
                    spacing: 20
                ) {
                    ForEach(movies) { movie in
                        movieCell(for: movie)
                            .onAppear {
                                onLoadMore?(movie)
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                if isLoadingMore {
                    ProgressView()
                        .tint(.appPrimaryText)
                        .padding(.vertical, 8)
                }
            }
            .padding(.bottom, 96)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Subviews
    @ViewBuilder
    private func movieCell(for movie: Movie) -> some View {
        let link = NavigationLink(value: AppRoute.movieDetail(movie.id)) {
            MovieCardView(movie: movie)
        }
        .buttonStyle(.plain)

        if let onRemoveMovie {
            link.contextMenu {
                Button(role: .destructive) {
                    onRemoveMovie(movie)
                } label: {
                    Label("Remove from Favorites", systemImage: "heart.slash")
                }
            }
        } else {
            link
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground.ignoresSafeArea()
        MovieGridView(
            movies: [
                Movie(
                    id: "tt0458339",
                    title: "Captain America: The First Avenger",
                    year: "2011",
                    type: "movie",
                    posterURL: nil
                ),
                Movie(
                    id: "tt0848228",
                    title: "The Avengers",
                    year: "2012",
                    type: "movie",
                    posterURL: nil
                )
            ]
        )
    }
}
