//
//  CineverseApp.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

@main
struct CineverseApp: App {

    // MARK: - Properties
    /// DI Container for whole app dependenies
    private let container = DIContainer()
    
    var body: some Scene {
        WindowGroup {
            AppCoordinatorView(container: container)
                .environment(\.imageLoader, container.imageLoader)
        }
    }
}
