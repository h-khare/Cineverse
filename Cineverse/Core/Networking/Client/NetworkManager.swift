//
//  NetworkManager.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

/// Executes URLSession requests, validates HTTP responses, and decodes JSON payloads.
final class NetworkManager: NetworkService {

    // MARK: - Properties
    private let baseURL: URL
    private let defaultQueryItems: [URLQueryItem]
    private let timeoutInterval: TimeInterval
    private let session: URLSession

    // MARK: - Initialization
    init(
        baseURL: URL,
        defaultQueryItems: [URLQueryItem] = [],
        timeoutInterval: TimeInterval = 30,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.defaultQueryItems = defaultQueryItems
        self.timeoutInterval = timeoutInterval
        self.session = session
    }

    // MARK: - NetworkService
    func request<T: Decodable & Sendable>(
        endpoint: any Endpoint,
        responseModel: T.Type
    ) async throws -> T {
        try Task.checkCancellation()

        let request = try buildRequest(for: endpoint)
        let (data, response) = try await execute(request)

        try Task.checkCancellation()
        try validateResponse(response)

        do {
            return try JSONDecoder().decode(responseModel, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}

// MARK: - Private Methods
private extension NetworkManager {

    func buildRequest(for endpoint: any Endpoint) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw NetworkError.invalidURL
        }

        let endpointNames = Set(endpoint.queryItems.map(\.name))
        let mergedDefaultItems = defaultQueryItems.filter { !endpointNames.contains($0.name) }
        let allItems = (components.queryItems ?? []) + mergedDefaultItems + endpoint.queryItems
        components.queryItems = allItems.isEmpty ? nil : allItems

        guard let finalURL = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: finalURL, timeoutInterval: timeoutInterval)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    func execute(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError {
            switch error.code {
            case .cancelled:
                throw CancellationError()
            case .notConnectedToInternet, .networkConnectionLost:
                throw NetworkError.noInternetConnection
            case .timedOut:
                throw NetworkError.requestTimeout
            default:
                throw NetworkError.transportError(error)
            }
        } catch {
            throw NetworkError.transportError(error)
        }
    }

    func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
    }
}
