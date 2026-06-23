//
//  RepositoriesDataSource.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol for repository data operations
protocol RepositoriesDataSourceProtocol {
    func fetchRepositories(sortBy: SortOption, forceRefresh: Bool) async throws -> [Repository]
    func searchRepositories(language: String, page: Int, sortBy: SortOption) async throws -> [Repository]
    func fetchPopularRepositories(page: Int, sortBy: SortOption) async throws -> [Repository]
}

/// Data source that coordinates between network and cache for repository data
final class RepositoriesDataSource: RepositoriesDataSourceProtocol {
    private let apiClient: GithubAPIClientProtocol
    private let cache: RepositoryCacheProtocol

    init(apiClient: GithubAPIClientProtocol, cache: RepositoryCacheProtocol = RepositoryCache()) {
        self.apiClient = apiClient
        self.cache = cache
    }

    /// Fetches public repositories from Github API with caching
    /// - Parameters:
    ///   - sortBy: Sort option for repositories
    ///   - forceRefresh: If true, bypasses cache and fetches fresh data from network
    /// - Returns: Array of repositories
    func fetchRepositories(sortBy: SortOption = .stars, forceRefresh: Bool = false) async throws -> [Repository] {
        Logger.debug("Attempting to fetch repositories with cache fallback, sortBy=\(sortBy.apiValue), forceRefresh=\(forceRefresh)", log: Logger.cache)

        // Try to load from cache first if valid (unless force refresh requested)
        if !forceRefresh, let cachedRepositories = try? self.cache.load(sortBy: sortBy), !cachedRepositories.isEmpty {
            Logger.info("Loaded \(cachedRepositories.count) repositories from cache (sortBy=\(sortBy.apiValue))", log: Logger.cache)
            return cachedRepositories
        }

        Logger.debug("Cache \(forceRefresh ? "bypassed" : "miss or empty"), fetching from network", log: Logger.cache)

        // Fetch from network (page 1 is the first page in GitHub API)
        do {
            let repositories = try await self.apiClient.fetchPopularRepositories(page: 1, sortBy: sortBy.apiValue)

            // Save to cache
            try? self.cache.save(repositories, sortBy: sortBy)
            Logger.info("Saved \(repositories.count) repositories to cache (sortBy=\(sortBy.apiValue))", log: Logger.cache)

            return repositories
        } catch {
            Logger.warning("Network fetch failed, checking for expired cache", log: Logger.cache)

            // Only use cache fallback if this wasn't a forced refresh
            // Force refresh means user explicitly wants fresh data, so we should fail rather than show stale data
            if !forceRefresh, let cachedRepositories = try? self.cache.load(sortBy: sortBy), !cachedRepositories.isEmpty {
                Logger.info("Using expired cache with \(cachedRepositories.count) repositories as fallback", log: Logger.cache)
                return cachedRepositories
            }

            Logger.error("No cache available or force refresh requested, throwing error", error: error, log: Logger.cache)
            throw error
        }
    }

    /// Searches repositories by programming language
    /// - Parameters:
    ///   - language: The programming language to filter by
    ///   - page: The page number for pagination
    ///   - sortBy: Sort criteria (stars, forks, updated)
    /// - Returns: Array of repositories matching the language
    func searchRepositories(language: String, page: Int = 1, sortBy: SortOption = .stars) async throws -> [Repository] {
        Logger.debug("Repository layer: searching for language='\(language)', page=\(page), sortBy=\(sortBy.apiValue)", log: Logger.viewModel)
        // Search results are not cached as they vary by query
        return try await self.apiClient.searchRepositories(language: language, page: page, sortBy: sortBy.apiValue)
    }

    /// Fetches popular repositories (stars > 1000) with pagination
    /// - Parameters:
    ///   - page: The page number for pagination
    ///   - sortBy: Sort criteria (stars, forks, updated)
    /// - Returns: Array of popular repositories
    func fetchPopularRepositories(page: Int = 1, sortBy: SortOption = .stars) async throws -> [Repository] {
        Logger.debug("Repository layer: fetching popular repositories, page=\(page), sortBy=\(sortBy.apiValue)", log: Logger.viewModel)
        // Use search API with stars:>1000 query for pagination
        return try await self.apiClient.fetchPopularRepositories(page: page, sortBy: sortBy.apiValue)
    }
}
