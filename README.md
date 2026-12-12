# Cineverse

Cineverse is a native iOS application built using Swift and SwiftUI that allows users to search for movies, explore movie details, and save their favorite movies for offline access. The application uses the OMDb API to retrieve movie information.

## Features

- Movie search with debounced input and automatic pagination.
- Detailed movie information.
- Save and remove favorite movies.
- Offline access to saved movies, including posters and movie details.
- Local search within saved movies.
- Asynchronous image loading with memory and disk caching.
- Network connectivity monitoring and offline alerts

## Architecture

I used **MVVM with Clean Architecture** to keep the UI, business logic, and data management separate.

Considering the scope of the assignment, I decided to maintain a shared layered structure instead of creating individual architectural layers for every feature.

- **Presentation (Features):** SwiftUI views and observable ViewModels responsible for UI state and user interactions.
- **Domain:** Business entities, repository protocols, and use cases.
- **Data:** API integration, local persistence, data mapping, and repository implementations.
- **Core:** Common infrastructure such as networking, image caching, connectivity monitoring, and the Core Data stack.
- **Shared:** Reusable UI components, extensions, and theme configurations.
- **App:** Application entry point, navigation coordination, and dependency injection.

Dependencies are managed through a centralized `DIContainer`, where services, repositories, use cases, and ViewModels are created lazily and injected wherever required.

This structure keeps the codebase organized, reduces coupling between components, and makes individual components easier to maintain and test.

## Navigation

The application uses SwiftUI's `NavigationStack` with a coordinator-based navigation approach.

The Home and Favorites tabs maintain their own navigation stacks to preserve navigation state when switching between tabs. The custom tab bar is automatically hidden when navigating to the movie detail screen.

## Movie Search and Pagination

Search input is debounced by 350 milliseconds to avoid making an API request on every keystroke.

Pagination is handled using the page number and total result count returned by the OMDb API. The next page is requested automatically when the user scrolls near the end of the current results.

Movie identifiers are used to prevent duplicate entries across pages.

The movie grid also adapts to the available screen width, displaying two columns on compact layouts and three columns on regular layouts.

## Image Loading and Caching

Instead of relying directly on SwiftUI's `AsyncImage`, I implemented a custom image loader to have better control over caching, concurrent requests, and offline image loading.

The implementation uses a two-level caching mechanism.

### Memory Cache

`NSCache` is used to store decoded images in memory for faster access while scrolling.

The cache is configured with a cost limit of 50 MB and a count limit of 100 images. Image cost is calculated based on the decoded pixel size rather than the compressed image data size.

### Disk Cache

`FileManager` is used to store downloaded image data in the application's Caches directory.

Image URLs are hashed using SHA-256 to generate unique and filesystem-safe filenames. This allows previously downloaded images to be reused across application launches, provided the cache has not been cleared.

### Image Loading Flow

1. Check whether the image is available in memory.
2. If not, look for the image in the disk cache.
3. If found on disk, decode it and store it back in memory.
4. If unavailable in both caches, download it using `URLSession`.
5. Validate the response, decode the image, and store it in both caches.

For local file URLs, the image is loaded directly from disk without making a network request.

### Concurrency and Request Management

Both the image loader and cache manager are implemented using Swift actors to protect shared mutable state from concurrent access.

The image loader also maintains a collection of ongoing download tasks. When multiple views request the same image URL, they reuse the existing task instead of initiating another network request.

The custom image view uses SwiftUI's `.task(id:)` to associate the loading operation with the view lifecycle and image URL.

This helps reduce redundant downloads, unnecessary memory usage, and image loading overhead while scrolling.

## Offline Persistence

I used **Core Data** to store favorite movies locally, as it provides native persistence and background context support without introducing an external database dependency.

When a movie is added to favorites, its complete details are stored locally rather than just its identifier. Existing records are updated based on the movie ID to avoid duplicate entries.

All database operations are performed using a background managed object context to avoid blocking the main thread.

### Offline Poster Storage

One important consideration was that the system can remove files from the Caches directory when storage is required.

To avoid losing posters associated with saved movies, I store them separately in the application's Application Support directory.

When a movie is saved, its poster is copied from the disk cache or downloaded if unavailable. The local poster path is then stored alongside the movie details in Core Data.

This keeps saved movie posters independent of the regular image cache.

### Retrieving Saved Movies

When opening a movie detail screen, the application first checks Core Data for an existing saved record. If available, the movie details and poster are loaded locally; otherwise, the information is fetched from the API.

Users can also search their saved movies locally by title or release year.

When a movie is removed from favorites, both the Core Data record and its dedicated poster file are deleted.

## Network Connectivity

Network connectivity is monitored using `NWPathMonitor`.

When the internet connection becomes unavailable, the application displays an alert with an option to navigate directly to the Saved Movies screen.

Network request errors are also handled separately, since an available network connection does not always guarantee successful API communication.

An internet connection is required for searching movies and retrieving new movie details. Previously saved movies remain accessible offline.

### API Key Configuration

For ease of evaluation, the free OMDb API key is already configured in the `.xcconfig` file, allowing the application to be cloned, built and run without any additional setup.

This is intentional for the scope of this assignment. In a production environment, API credentials would be managed securely and excluded from version control.
