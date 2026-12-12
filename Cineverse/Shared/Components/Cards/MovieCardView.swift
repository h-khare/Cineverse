//
//  MovieCardView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct MovieCardView: View {

    // MARK: - Environment
    @Environment(\.imageLoader)
    private var imageLoader

    // MARK: - Properties
    let movie: Movie

    // MARK: - Body
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            posterView
            AppText(movie.title, style: .labelLarge, lineLimit: 2)
            AppText(movie.year, style: .bodySmall, color: .appPrimaryText.opacity(0.75))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - Subviews
    private var posterView: some View {
        Color.gray.opacity(0.15)
            .aspectRatio(154.0 / 184.0, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    CachedAsyncImage(url: URL(string: movie.posterURL ?? ""), loader: imageLoader) { phase in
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
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var loadingView: some View {
        ZStack {
            Color.gray.opacity(0.15)

            ProgressView()
                .tint(.white)
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()
        MovieCardView(
            movie: Movie(
                id: "tt0458339",
                title: "Captain America: The First Avenger",
                year: "2011",
                type: "movie",
                posterURL: nil
            )
        )
        .frame(width: 170)
    }
}
