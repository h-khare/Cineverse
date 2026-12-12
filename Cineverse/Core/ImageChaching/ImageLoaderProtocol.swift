//
//  ImageLoaderProtocol.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import UIKit

/// Loads and decodes images from local file URLs or remote endpoints.
protocol ImageLoaderProtocol: Sendable {
    func loadImage(from url: URL) async throws -> UIImage
}
