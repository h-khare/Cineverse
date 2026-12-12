//
//  NetworkService.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

// MARK: - NetworkService

/// Executes network requests for endpoints and decodes JSON responses.
protocol NetworkService: Sendable {

    func request<T: Decodable & Sendable>(
        endpoint: any Endpoint,
        responseModel: T.Type
    ) async throws -> T
}
