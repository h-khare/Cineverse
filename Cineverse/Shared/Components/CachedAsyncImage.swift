//
//  CachedAsyncImage.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct CachedAsyncImage<Content: View>: View {

    // MARK: - Properties
    private let url: URL?
    private let loader: any ImageLoaderProtocol
    private let content: (AsyncImagePhase) -> Content
    @State private var phase: AsyncImagePhase = .empty

    // MARK: - Initialization
    init(
        url: URL?,
        loader: any ImageLoaderProtocol,
        @ViewBuilder content: @escaping (AsyncImagePhase) -> Content
    ) {
        self.url = url
        self.loader = loader
        self.content = content
    }

    // MARK: - Body
    var body: some View {
        content(phase)
            .task(id: url) {
                await loadImage()
            }
    }

    // MARK: - Private Methods

    /// Fetches the image for `url` via `ImageLoaderProtocol` and updates `phase` for SwiftUI rendering.
    @MainActor
    private func loadImage() async {
        phase = .empty
        guard let url else {
            phase = .failure(ImageLoadingError.invalidURL)
            return
        }
        do {
            let image = try await loader.loadImage(from: url)
            try Task.checkCancellation()
            phase = .success(Image(uiImage: image))
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            phase = .failure(error)
        }
    }
}
