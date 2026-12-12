//
//  MainView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct MainView: View {

    // MARK: - Properties
    private let container: DIContainer
    private let networkMonitor: NetworkMonitor
    @State private var selection: TabItem = .home
    @State private var homePath: [AppRoute] = []
    @State private var favoritesPath: [AppRoute] = []
    @State private var homeViewModel: HomeViewModel
    @State private var favoritesViewModel: FavoritesViewModel
    @State private var showOfflineAlert: Bool = false

    private var isTabBarHidden: Bool {
        switch selection {
        case .home:
            !homePath.isEmpty
        case .favorite:
            !favoritesPath.isEmpty
        }
    }

    // MARK: - Initialization
    init(container: DIContainer) {
        self.container = container
        self.networkMonitor = container.networkMonitor
        _homeViewModel = State(initialValue: container.makeHomeViewModel())
        _favoritesViewModel = State(initialValue: container.makeFavoritesViewModel())
    }

    init() {
        let container = DIContainer()
        self.container = container
        self.networkMonitor = container.networkMonitor
        _homeViewModel = State(initialValue: container.makeHomeViewModel())
        _favoritesViewModel = State(initialValue: container.makeFavoritesViewModel())
    }

    // MARK: - Body
    var body: some View {
        AppTabBarView(selection: $selection, isTabBarHidden: isTabBarHidden) {
            NavigationStack(path: $homePath) {
                HomeView(viewModel: homeViewModel)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabBarItem(item: .home, selection: $selection)

            NavigationStack(path: $favoritesPath) {
                FavoritesView(viewModel: favoritesViewModel)
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .tabBarItem(item: .favorite, selection: $selection)
        }
        .onChange(of: selection) { _, newSelection in
            if newSelection == .favorite {
                Task {
                    await favoritesViewModel.loadSavedMovies()
                }
            }
        }
        .onChange(of: favoritesPath) { _, newPath in
            if newPath.isEmpty {
                Task {
                    await favoritesViewModel.loadSavedMovies()
                }
            }
        }
        .onChange(of: networkMonitor.isConnected) { _, isConnected in
            if !isConnected {
                showOfflineAlert = true
            }
        }
        .onChange(of: homeViewModel.offlineTriggerCount) { _, _ in
            showOfflineAlert = true
        }
        .task {
            if !networkMonitor.isConnected {
                showOfflineAlert = true
            }
        }
        .alert("Internet is Off", isPresented: $showOfflineAlert) {
            if selection != .favorite {
                Button("Saved Movies") {
                    selection = .favorite
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your internet connection appears to be off. Check your connection or browse your saved movies offline.")
        }
    }

    // MARK: - Private Methods
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .movieDetail(let movieId):
            MovieDetailView(
                viewModel: container.makeMovieDetailViewModel(movieId: movieId)
            )
        }
    }
}

#Preview {
    MainView()
}
