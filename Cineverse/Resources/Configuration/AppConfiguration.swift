//
//  AppConfiguration.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

enum AppConfiguration {

    static let baseURL = URL(string: "https://www.omdbapi.com/")!

    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "OMDB_API_KEY") as? String ?? ""
    }
}
