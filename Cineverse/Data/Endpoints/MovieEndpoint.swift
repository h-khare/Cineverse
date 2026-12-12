//
//  MovieEndpoint.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

enum MovieEndpoint: Endpoint {
    case search(MovieSearchRequestDTO)
    case detail(movieId: String)
}

// MARK: - Endpoint
extension MovieEndpoint {

    var method: HttpMethod {
        switch self {
        case .search, .detail:
            return .GET
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .search(let request):
            return [
                URLQueryItem(name: "s", value: request.search),
                URLQueryItem(name: "page", value: String(request.page)),
                URLQueryItem(name: "type", value: request.type)
            ]
        case .detail(let movieId):
            return [
                URLQueryItem(name: "i", value: movieId)
            ]
        }
    }
}
