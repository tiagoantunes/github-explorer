//
//  RepositoryRepository.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol for repository data operations
protocol RepositoryRepositoryProtocol {
    func fetchRepositories() async throws -> [Repository]
    func searchRepositories(language: String, page: Int) async throws -> [Repository]
}

/// Repository pattern implementation that coordinates between network and cache
final class RepositoryRepository: RepositoryRepositoryProtocol {
    private let apiClient: GithubAPIClientProtocol
    private let cache: RepositoryCacheProtocol

    init(apiClient: GithubAPIClientProtocol, cache: RepositoryCacheProtocol = RepositoryCache()) {
        self.apiClient = apiClient
        self.cache = cache
    }

    /// Fetches public repositories from Github API with caching
    /// - Returns: Array of repositories
    func fetchRepositories() async throws -> [Repository] {
        // Try to load from cache first if valid
        if let cachedRepositories = try? self.cache.load(), !cachedRepositories.isEmpty {
            return cachedRepositories
        }

        // Fetch from network
        do {
            let repositories = try await self.apiClient.fetchPublicRepositories(since: 0)

            // Save to cache
            try? self.cache.save(repositories)

            return repositories
        } catch {
            // If network fails and we have expired cache, use it as fallback
            if let cachedRepositories = try? self.cache.load(), !cachedRepositories.isEmpty {
                return cachedRepositories
            }

            throw error
        }
    }

    /// Searches repositories by programming language
    /// - Parameters:
    ///   - language: The programming language to filter by
    ///   - page: The page number for pagination
    /// - Returns: Array of repositories matching the language
    func searchRepositories(language: String, page: Int = 1) async throws -> [Repository] {
        // Search results are not cached as they vary by query
        return try await self.apiClient.searchRepositories(language: language, page: page)
    }
}
