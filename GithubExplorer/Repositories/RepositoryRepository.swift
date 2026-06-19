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
    func searchRepositories(language: String) async throws -> [Repository]
}

/// Repository pattern implementation that coordinates between network and cache
final class RepositoryRepository: RepositoryRepositoryProtocol {
    private let apiClient: GithubAPIClientProtocol

    init(apiClient: GithubAPIClientProtocol) {
        self.apiClient = apiClient
    }

    /// Fetches public repositories from Github API
    /// - Returns: Array of repositories
    func fetchRepositories() async throws -> [Repository] {
        return try await self.apiClient.fetchPublicRepositories(since: 0)
    }

    /// Searches repositories by programming language
    /// - Parameter language: The programming language to filter by
    /// - Returns: Array of repositories matching the language
    func searchRepositories(language: String) async throws -> [Repository] {
        return try await self.apiClient.searchRepositories(language: language)
    }
}
