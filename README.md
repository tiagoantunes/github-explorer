# Github Explorer

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17.0+-blue.svg" alt="iOS 17.0+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange.svg" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/Tests-122%20Passing-green.svg" alt="Tests">
  <img src="https://img.shields.io/badge/Architecture-Clean%20Architecture-purple.svg" alt="Clean Architecture">
</p>

A professional iOS app for browsing GitHub repositories. Demonstrates Clean Architecture, modern Swift, and proficiency in both UIKit and SwiftUI.

## 📱 Screenshots

<p align="center">
  <img src="Screenshots/repositories-list.png" width="30%" alt="Repositories List">
  <img src="Screenshots/search-filter.png" width="30%" alt="Search & Filter">
  <img src="Screenshots/repository-detail.png" width="30%" alt="Repository Detail">
</p>

> **Note:** Screenshots coming soon. Run the app to see it in action!

## ✨ Features

- 📱 **Two-Column Grid** - UICollectionView compositional layout
- 🔍 **Language Search** - Filter by programming language
- 🔄 **Smart Sorting** - By stars, forks, or last updated
- 💾 **Offline Mode** - 1-hour cache with offline support
- ⬇️ **Pull-to-Refresh** - Native iOS gesture
- ✨ **Smooth Transitions** - Shared element animations
- 🎯 **Pagination** - Infinite scroll with loading states

## 🏗️ Architecture

Clean Architecture with clear separation: **Domain ← Data ← Presentation**

### Pattern: Clean Architecture + MVVM-C

```
┌─────────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                           │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Views (UIKit + SwiftUI)                                  │  │
│  │  • RepositoriesViewController (UIKit Compositional)       │  │
│  │  • RepositoryDetailView (SwiftUI Declarative)             │  │
│  │  • Components (Cells, State Views, Transitions)           │  │
│  └────────────────────────┬─────────────────────────────────┘  │
│                            │                                     │
│                            ▼                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  ViewModels (@Observable iOS 17+)                         │  │
│  │  • RepositoriesViewModel                                  │  │
│  │  • RepositoryDetailViewModel                              │  │
│  │  • State Management, Business Logic                       │  │
│  └────────────────────────┬─────────────────────────────────┘  │
│                            │                                     │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Coordinators (Navigation)                                │  │
│  │  • AppCoordinator, RepositoriesCoordinator                │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────┼─────────────────────────────────────┘
                             │ Protocol (RepositoriesDataSourceProtocol)
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                          DATA LAYER                              │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  RepositoriesDataSource (Coordination)                    │  │
│  │  • Coordinates Network + Cache                            │  │
│  │  • Offline-first Strategy                                 │  │
│  └────────────┬─────────────────────────┬───────────────────┘  │
│               │                         │                       │
│               ▼                         ▼                       │
│  ┌─────────────────────┐   ┌────────────────────────────────┐ │
│  │  Network            │   │  Cache                         │ │
│  │  • GithubAPIClient  │   │  • RepositoryCache             │ │
│  │    (Actor-based)    │   │  • UserDefaults + Expiry       │ │
│  │  • DTOs + Mappers   │   │  • Sort-based Keys             │ │
│  │  • APIEndpoint      │   │                                │ │
│  └─────────────────────┘   └────────────────────────────────┘ │
└────────────────────────────┼─────────────────────────────────────┘
                             │ Maps to
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                         DOMAIN LAYER                             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Domain Models (Business Logic)                           │  │
│  │  • Repository, Owner, SearchResponse, SortOption          │  │
│  │  • Protocol Abstractions (RepositoryProtocol, etc.)       │  │
│  │  • No dependencies on outer layers                        │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘

Dependency Rule: Domain ← Data ← Presentation
(Inner layers know nothing about outer layers)
```

### Key Decisions

- **UIKit for List** - Better performance for complex collection views
- **SwiftUI for Detail** - Simpler for static content
- **Clean Architecture** - Domain independent, Data coordinates, Presentation consumes
- **DTO + Mapper Pattern** - API structure separated from domain models
- **@Observable** - Modern state management (iOS 17+, no Combine)
- **Actor-based Network** - Thread-safe at compile time
- **No Dependencies** - Native URLSession + AsyncImage

## 🚀 Quick Start

```bash
git clone https://github.com/yourusername/github-explorer.git
cd github-explorer
open GithubExplorer.xcodeproj
```

Press `Cmd+R` to run, `Cmd+U` to test (122 tests, all passing ✅)

## 🧪 Testing

- **122 unit tests** covering all layers
- **Domain tests** - Model validation
- **Data tests** - Network, DTOs, mappers, cache
- **Presentation tests** - ViewModels, ViewControllers, components

## 📊 Tech Stack

- **Swift 5.9** - Async/await, actors, @Observable
- **UIKit** - Compositional layout, custom transitions
- **SwiftUI** - Declarative detail screen
- **Clean Architecture** - Protocol-oriented design
- **No external dependencies** - Native frameworks only

## 📁 Project Structure

```
GithubExplorer/
├── App/                 # AppDelegate, DependencyContainer
├── Domain/              # Repository, Owner, SearchResponse, SortOption
├── Data/
│   ├── Network/
│   │   ├── DTOs/        # RepositoryDTO, OwnerDTO (with .toDomain())
│   │   ├── GithubAPIClient.swift
│   │   ├── APIEndpoint.swift
│   │   └── NetworkError.swift
│   ├── Cache/
│   │   └── RepositoryCache.swift
│   └── RepositoriesDataSource.swift
├── Presentation/
│   ├── Coordinators/    # AppCoordinator, RepositoriesCoordinator
│   └── Screens/
│       ├── RepositoriesList/
│       │   ├── RepositoriesViewController.swift
│       │   ├── RepositoriesViewModel.swift
│       │   └── Components/  # Cell, LoadingFooter, StateViews
│       └── RepositoryDetail/
│           ├── RepositoryDetailView.swift
│           ├── RepositoryDetailViewModel.swift
│           └── Components/  # OwnerHeader, Sections, etc.
└── Common/
    ├── Logging/         # Logger
    ├── Localization/    # Type-safe L10n
    ├── ViewState/       # ViewState, PaginationState
    └── Extensions/      # (Reserved)

GithubExplorerTests/     # Mirrors app structure
├── Domain/
├── Data/
├── Presentation/
└── Mocks/
```

## 🎯 Highlights

- ✅ **Clean Architecture** - Proper dependency inversion
- ✅ **Protocol-Oriented** - Testable with mocks
- ✅ **Screen-Based Organization** - Scalable structure
- ✅ **DTO + Mappers** - Consolidated in DTO extensions
- ✅ **Thread-Safe** - Actor-based networking
- ✅ **Modern Swift** - Async/await, @Observable
- ✅ **122 Tests** - All passing, fast execution
- ✅ **Zero Dependencies** - Native frameworks only

## 📄 License

Copyright © 2026 Tiago Antunes. All rights reserved.

## 👤 Author

**Tiago Antunes**
- GitHub: [@tiagoantunes](https://github.com/tiagoantunes)
- Email: tiagoantunes7@gmail.com

---

<p align="center">
  Built with ❤️ using Swift, UIKit, SwiftUI, and Claude Code
</p>
