//
//  CineverseApp.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

@main
struct CineverseApp: App {

    private let container = DIContainer()
    var body: some Scene {
        WindowGroup {
            AppCoordinatorView(container: container)
                .environment(\.imageLoader, container.imageLoader)
        }
    }
}
