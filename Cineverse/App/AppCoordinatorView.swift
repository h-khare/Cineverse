//
//  AppCoordinatorView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct AppCoordinatorView: View {

    // MARK: - Properties
    @State private var isShowingSplash = true
    private let container: DIContainer
    private let splashDuration: Duration

    // MARK: - Initialization
    init(
        container: DIContainer,
        splashDuration: Duration = .seconds(2)
    ) {
        self.container = container
        self.splashDuration = splashDuration
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            if isShowingSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                MainView(container: container)
                    .transition(.opacity)
            }
        }
        .task {
            guard isShowingSplash else { return }
            try? await Task.sleep(for: splashDuration)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.35)) {
                isShowingSplash = false
            }
        }
    }
}

#Preview {
    AppCoordinatorView(container: DIContainer())
}
