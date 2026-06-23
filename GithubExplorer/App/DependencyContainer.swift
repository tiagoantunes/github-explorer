//
//  DependencyContainer.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

// Note: This file intentionally has no imports beyond Foundation.
// All types (GithubAPIClient, RepositoriesDataSource, etc.) are resolved
// through the module's internal visibility.

/// Dependency Injection Container for managing app dependencies
/// Follows the Composition Root pattern for dependency creation and injection
final class DependencyContainer {

    // MARK: - Singleton Instances

    /// Shared API client instance (singleton for connection pooling and rate limiting)
    private lazy var apiClient: GithubAPIClientProtocol = {
        return GithubAPIClient()
    }()

    /// Shared cache instance (singleton for consistent cache state)
    private lazy var cache: RepositoryCacheProtocol = {
        return RepositoryCache()
    }()

    // MARK: - Factory Methods

    /// Creates a repository instance with injected dependencies
    /// - Returns: Repository with API client and cache injected
    func makeRepositoriesDataSource() -> RepositoriesDataSourceProtocol {
        return RepositoriesDataSource(apiClient: self.apiClient, cache: self.cache)
    }

    /// Creates a RepositoriesViewModel with injected repository
    /// - Returns: ViewModel for repositories list screen
    func makeRepositoriesViewModel() -> RepositoriesViewModel {
        return RepositoriesViewModel(repository: self.makeRepositoriesDataSource())
    }

    /// Creates a RepositoryDetailViewModel with the given repository data
    /// - Parameter repository: The repository to display details for
    /// - Returns: ViewModel for repository detail screen with avatar visibility state
    func makeRepositoryDetailViewModel(repository: Repository) -> RepositoryDetailViewModel {
        let avatarVisibility = AvatarVisibility()
        return RepositoryDetailViewModel(repository: repository, avatarVisibility: avatarVisibility)
    }

    // MARK: - Testing Support

    /// Creates a test container with mock dependencies
    /// Useful for unit testing and UI testing
    /// - Parameters:
    ///   - apiClient: Mock API client for testing
    ///   - cache: Mock cache for testing
    /// - Returns: Container configured for testing
    static func makeTestContainer(
        apiClient: GithubAPIClientProtocol? = nil,
        cache: RepositoryCacheProtocol? = nil
    ) -> DependencyContainer {
        let container = DependencyContainer()

        if let apiClient = apiClient {
            container.apiClient = apiClient
        }

        if let cache = cache {
            container.cache = cache
        }

        return container
    }
}
