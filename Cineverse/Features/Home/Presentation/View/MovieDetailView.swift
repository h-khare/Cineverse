//
//  MovieDetailView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct MovieDetailView: View {

    // MARK: - Environment
    @Environment(\.imageLoader) private var imageLoader

    // MARK: - Properties
    @State private var viewModel: MovieDetailViewModel

    // MARK: - Initialization
    init(viewModel: MovieDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            contentView
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            if viewModel.movieDetail != nil {
                Task {
                    await viewModel.refreshSavedStatus()
                }
            }
        }
        .task(id: viewModel.movieId) {
            if viewModel.movieDetail == nil {
                await viewModel.fetchMovieDetail()
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if viewModel.isLoading && viewModel.movieDetail == nil {
            ProgressView()
                .tint(.appPrimaryText)
        } else if let errorMessage = viewModel.errorMessage, viewModel.movieDetail == nil {
            errorPlaceholder(message: errorMessage)
        } else if let detail = viewModel.movieDetail {
            detailContent(detail)
        }
    }

    private func detailContent(_ detail: MovieDetailEntity) -> some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    movieImage(
                        posterURL: detail.posterURL,
                        width: geo.size.width,
                        height: geo.size.height * 0.45
                    )
                    movieDetail(detail)
                    releaseDate(detail)
                    description(detail)
                }
                .padding(.bottom, 32)
            }
            .ignoresSafeArea(edges: [.top])
        }
    }
}

// MARK: - Subviews
private extension MovieDetailView {

    func movieImage(posterURL: String?, width: CGFloat, height: CGFloat) -> some View {
        CachedAsyncImage(url: URL(string: posterURL ?? ""), loader: imageLoader) { phase in
            switch phase {
            case .empty:
                loadingView
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(.test)
                    .resizable()
                    .scaledToFill()
            @unknown default:
                Image(.test)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: width, height: height)
        .clipped()
    }

    var loadingView: some View {
        ZStack {
            Color.gray.opacity(0.15)
            ProgressView()
                .tint(.white)
        }
    }

    func movieDetail(_ detail: MovieDetailEntity) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                AppText(detail.title, style: .titleLarge)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .resizable()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(.appGray)

                    let ratingText = detail.imdbRating.map { "\($0) (IMDB)" } ?? "Not rated"
                    AppText(ratingText, style: .bodySmall)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                RoundedRectangle(cornerRadius: 0.5)
                    .fill(.appGray.opacity(0.2))
                    .frame(height: 1)
                    .padding(.top, 12)
            }

            Button {
                Task {
                    await viewModel.toggleSave()
                }
            } label: {
                Image(systemName: viewModel.isSaved ? "heart.fill" : "heart")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(viewModel.isSaved ? .appPrimary : .appPrimaryText)
            }
        }
        .padding(.horizontal, 16)
    }

    func releaseDate(_ detail: MovieDetailEntity) -> some View {
        VStack(spacing: 18) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    AppText("Release Date", style: .bodyLarge)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    AppText(detail.released ?? detail.year, style: .bodySmall, color: .appGray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                VStack(alignment: .leading, spacing: 4) {
                    AppText("Genre", style: .bodyLarge)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    AppText(detail.genre ?? "N/A", style: .bodySmall, color: .appGray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            RoundedRectangle(cornerRadius: 0.5)
                .fill(.appGray.opacity(0.2))
                .frame(height: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    func description(_ detail: MovieDetailEntity) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            AppText("Story Plot", style: .bodyLarge)
                .frame(maxWidth: .infinity, alignment: .leading)
            AppText(detail.plot ?? "No plot available.", style: .bodySmall, color: .appGray)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    func errorPlaceholder(message: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 36))
                .foregroundStyle(.appPrimaryText.opacity(0.6))

            AppText("Something went wrong", style: .titleMedium, alignment: .center)

            AppText(
                message,
                style: .bodyMedium,
                color: .appPrimaryText.opacity(0.7),
                alignment: .center
            )
            .padding(.horizontal, 32)

            AppText("Try Again", style: .buttonMedium, color: .appPrimary) {
                Task {
                    await viewModel.fetchMovieDetail()
                }
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(
            viewModel: DIContainer().makeMovieDetailViewModel(movieId: "tt2527336")
        )
    }
}
