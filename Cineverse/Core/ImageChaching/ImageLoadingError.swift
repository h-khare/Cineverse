//
//  ImageLoadingError.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

enum ImageLoadingError: LocalizedError {

    case invalidResponse
    case invalidImageData
    case invalidURL

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid server response."

        case .invalidImageData:
            return "Unable to decode image data."

        case .invalidURL:
            return "Invalid image URL."
        }
    }
}
