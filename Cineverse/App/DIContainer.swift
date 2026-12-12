//
//  DIContainer.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation

@MainActor
final class DIContainer {

    // MARK: - Networking
    private lazy var networkService: any NetworkService = {
        NetworkManager(
            baseURL: AppConfiguration.baseURL,
            defaultQueryItems: [
                URLQueryItem(name: "apikey", value: AppConfiguration.apiKey)
            ]
        )
    }()

    // MARK: - Persistence
    private lazy var coreDataStack: CoreDataStack = {
        CoreDataStack()
    }()

    private lazy var movieLocalDataSource: any MovieLocalDataSource = {
        CoreDataMovieLocalDataSource(
            coreDataStack: coreDataStack,
            imageCache: imageCache
        )
    }()

    // MARK: - Services
    private lazy var movieService: any MovieService = {
        MovieServiceImpl(networkManager: networkService)
    }()

    // MARK: - Repositories
    private lazy var movieRepository: any MovieRepository = {
        MovieRepositoryImpl(
            movieService: movieService,
            localDataSource: movieLocalDataSource
        )
    }()

    // MARK: - Use Cases
    private lazy var moviesUseCase: MoviesUseCase = {
        MoviesUseCase(repository: movieRepository)
    }()

    private lazy var savedMoviesUseCase: SavedMoviesUseCase = {
        SavedMoviesUseCase(repository: movieRepository)
    }()

    // MARK: - Image Caching
    private lazy var imageURLSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.urlCache = nil
        configuration.httpMaximumConnectionsPerHost = 6
        configuration.timeoutIntervalForRequest = 30
        return URLSession(configuration: configuration)
    }()

    private(set) lazy var imageCache: any ImageCacheProtocol = {
        ImageCacheManager(
            memoryLimit: 50 * 1024 * 1024,
            countLimit: 100
        )
    }()

    private(set) lazy var imageLoader: any ImageLoaderProtocol = {
        ImageLoader(
            cache: imageCache,
            session: imageURLSession
        )
    }()

    private(set) lazy var networkMonitor = NetworkMonitor()

    // MARK: - Initialization
    init() {}
}

// MARK: - ViewModel Factory
extension DIContainer {

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(moviesUseCase: moviesUseCase)
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(savedMoviesUseCase: savedMoviesUseCase)
    }

    func makeMovieDetailViewModel(movieId: String) -> MovieDetailViewModel {
        MovieDetailViewModel(
            movieUseCase: moviesUseCase,
            savedMoviesUseCase: savedMoviesUseCase,
            movieId: movieId
        )
    }
}
