//
//  NetworkError.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

enum NetworkError: Error, Sendable {
    case invalidURL
    case invalidResponse
    case noInternetConnection
    case requestTimeout
    case serverError(statusCode: Int)
    case decodingFailed(Error)
    case transportError(Error)
    case apiError(String)
}

extension NetworkError: LocalizedError {

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "An invalid response was received."
        case .noInternetConnection:
            return "No internet connection."
        case .requestTimeout:
            return "The request timed out. Please try again."
        case .serverError(let statusCode):
            return "Request failed with status code \(statusCode)."
        case .decodingFailed:
            return "Unable to process the server response."
        case .transportError:
            return "Unable to connect to the server."
        case .apiError(let message):
            return message
        }
    }
}
