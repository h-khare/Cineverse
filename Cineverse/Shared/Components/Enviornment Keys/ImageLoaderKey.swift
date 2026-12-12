//
//  ImageLoaderKey.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

// MARK: - Environment Key
private struct ImageLoaderKey: EnvironmentKey {
    static let defaultValue: any ImageLoaderProtocol = ImageLoader(cache: ImageCacheManager())
}

// MARK: - Environment Values
extension EnvironmentValues {
    var imageLoader: any ImageLoaderProtocol {
        get {
            self[ImageLoaderKey.self]
        }
        set {
            self[ImageLoaderKey.self] = newValue
        }
    }
}
