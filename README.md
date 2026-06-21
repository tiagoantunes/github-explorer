# Github Explorer

An iOS app for browsing public Github repositories, built as a technical demonstration of iOS development skills.

## Features

- **Browse Repositories**: View popular Github repositories in a two-column grid layout
- **Search by Language**: Filter repositories by programming language (Swift, Rust, Python, etc.)
- **Sort Options**: Sort repositories by stars, forks, or last updated date
- **Repository Details**: View detailed information including stars, forks, language, and last update
- **Pull-to-Refresh**: Refresh repository data with native iOS pull-to-refresh gesture
- **Offline Mode**: Browse cached repositories when offline (1-hour cache)
- **Shared Element Transitions**: Smooth avatar animation when navigating between screens
- **Error Handling**: Comprehensive error states with retry functionality
- **Loading States**: Visual feedback during data loading and pagination

## Requirements

- **iOS**: 17.0+
- **Xcode**: 15.0+
- **Swift**: 5.9+

## Build Instructions

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd github-explorer
   ```

2. Generate the Xcode project using XcodeGen:
   ```bash
   xcodegen generate
   ```

3. Open the project in Xcode:
   ```bash
   open GithubExplorer.xcodeproj
   ```

4. Select a simulator or device and press `Cmd+R` to build and run

5. Run tests with `Cmd+U`

## Architecture

### Pattern
- **MVVM + Coordinator**: Separation of concerns with clear responsibilities
  - **Models**: Data structures (Repository, Owner)
  - **ViewModels**: Business logic and state management using @Observable (iOS 17+)
  - **Views**: UI implementation (UIKit for list, SwiftUI for detail)
  - **Coordinators**: Navigation flow management

### Key Components

**Networking Layer**
- `GithubAPIClient`: Actor-based API client using async/await
- `NetworkError`: Comprehensive error types including rate limiting
- `APIEndpoint`: Type-safe endpoint definitions

**Data Layer**
- `RepositoryRepository`: Coordinates between network and cache
- `RepositoryCache`: UserDefaults-based caching with 1-hour expiry
- Protocol-oriented design for testability

**UI Layer**
- **List Screen** (UIKit): UICollectionView with compositional layout (2-column grid)
- **Detail Screen** (SwiftUI): Clean, declarative UI with AsyncImage
- **Custom Transitions**: Shared element animation with avatar morphing between screens
- **Adaptive Layout**: Safe area support for notch/Dynamic Island in all orientations

### State Management
- **@Observable Macro** (iOS 17+): Modern Swift observation framework
- **@MainActor**: Thread-safe UI updates
- **Task-based Concurrency**: Structured async/await patterns

## Key Technical Decisions

### UIKit for List Screen
**Why**: Better performance and flexibility for complex collection views
- Compositional layout provides precise control over grid appearance
- Self-sizing cells with Auto Layout
- Native pull-to-refresh integration
- Better scrolling performance for large datasets

### SwiftUI for Detail Screen
**Why**: Demonstrates proficiency in both frameworks
- Simpler implementation for static content
- Declarative syntax reduces boilerplate
- Native AsyncImage for avatar loading
- Modern iOS development approach

### Search API Instead of /repositories Endpoint
**Why**: Complete data availability
- The `/repositories` endpoint doesn't include stars, forks, or language
- Search API with "stars:>1000" query provides complete repository data
- Ensures consistent UI presentation

### UserDefaults for Caching
**Why**: Appropriate for the dataset size
- Simple implementation for small datasets
- 1-hour expiry balances freshness and offline availability
- Easy to upgrade to CoreData if needed
- No external dependencies

### No External Dependencies
**Why**: Minimize complexity and demonstrate native skills
- URLSession with async/await is modern and robust
- AsyncImage handles image loading efficiently
- Shows understanding of native iOS frameworks
- Reduces build time and app size

### Actor-Based API Client
**Why**: Thread safety and modern Swift concurrency
- Prevents data races at compile time
- Clean async/await interface
- Structured concurrency with proper cancellation

## Trade-offs

### Rate Limiting
**Current**: Unauthenticated API requests (60/hour limit)
**Alternative**: Could add Github token for 5,000/hour, but requires user setup

### Image Caching
**Current**: Simple AsyncImage with native caching
**Alternative**: SDWebImage/Kingfisher for advanced features, but adds dependency

### Search Scope
**Current**: Language-only search
**Alternative**: Full-text search across name/description would be more flexible

### Cache Storage
**Current**: UserDefaults (suitable for small datasets)
**Alternative**: CoreData for larger datasets or complex queries

### Pagination Strategy
**Current**: Load more on scroll with loading footer
**Alternative**: Infinite scroll or "Load More" button for more explicit control

## Testing

The app includes **53 comprehensive tests** covering both unit and UI testing:

### Unit Tests (28 tests)
- **API Client**: Network requests, error handling, response parsing
- **Repository Layer**: Fetch operations, search functionality, error propagation
- **Cache Layer**: Save, load, expiry, and clear operations
- **ViewModels**: State management, data transformation, error handling
- **Models**: JSON encoding/decoding, nullable field handling

### UI Tests (25 tests)
- **App Launch**: Initial load, navigation structure
- **Sort Functionality**: Changing sort options (stars, forks, last updated)
- **Search**: Language filtering, search bar interaction
- **Repository List**: Cell display, navigation, scrolling, pagination
- **Pull-to-Refresh**: Gesture interaction and data reload
- **Repository Detail**: Detail view display, navigation back
- **Performance**: App launch metrics

Run all tests:
```bash
xcodebuild test -project GithubExplorer.xcodeproj -scheme GithubExplorer -destination 'platform=iOS Simulator,name=iPhone 15'
```

Or press `Cmd+U` in Xcode.

## Project Structure

```
GithubExplorer/
├── App/
│   ├── AppDelegate.swift
│   └── SceneDelegate.swift
├── Coordinators/
│   ├── AppCoordinator.swift
│   └── RepositoriesCoordinator.swift
├── Models/
│   ├── Repository.swift
│   ├── Owner.swift
│   └── SearchResponse.swift
├── Networking/
│   ├── GithubAPIClient.swift
│   ├── APIEndpoint.swift
│   └── NetworkError.swift
├── Repositories/
│   └── RepositoryRepository.swift
├── Cache/
│   └── RepositoryCache.swift
├── ViewModels/
│   ├── RepositoriesViewModel.swift
│   └── RepositoryDetailViewModel.swift
├── Views/
│   ├── Repositories/
│   │   ├── RepositoriesViewController.swift
│   │   ├── RepositoryCell.swift
│   │   ├── LoadingFooterView.swift
│   │   └── RepositoryTransitionAnimator.swift
│   └── RepositoryDetail/
│       └── RepositoryDetailView.swift
└── Resources/
    └── Assets.xcassets

GithubExplorerTests/
├── Networking/
├── Repositories/
├── Cache/
├── ViewModels/
├── Models/
└── Mocks/

GithubExplorerUITests/
└── GithubExplorerUITests.swift
```

## Future Improvements

- **Authentication**: Add Github OAuth for higher rate limits and private repos
- **Favorites**: Bookmark repositories with local persistence
- **Advanced Search**: Full-text search with filters (stars, forks, topics)
- **Dark Mode**: Enhanced theme support with custom colors
- **Share**: Share repository links via system share sheet
- **Deep Linking**: Open specific repositories via URL scheme
- **Rotation Transition**: Handle orientation changes during navigation transitions

## Development Process

This project was developed using Claude Code (AI-assisted development) following professional iOS development practices:

- Incremental, logical git commits
- Test-driven development approach
- Protocol-oriented design for testability
- Modern Swift concurrency (async/await, actors)
- Comprehensive error handling
- Clean architecture patterns

See `AI.md` for details on AI prompts and development decisions.

## License

Copyright © 2026 Tiago Antunes. All rights reserved.
