//
//  Endpoint.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

enum HttpMethod: String, Sendable {
    case GET = "GET"
}

/// Defines the HTTP method and query parameters for an API endpoint.
protocol Endpoint: Sendable {
    var method: HttpMethod { get }
    var queryItems: [URLQueryItem] { get }
}

extension Endpoint {
    var method: HttpMethod { .GET }
    var queryItems: [URLQueryItem] { [] }
}
