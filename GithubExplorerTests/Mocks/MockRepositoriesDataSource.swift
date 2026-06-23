//
//  MockRepositoriesDataSource.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation
@testable import GithubExplorer

/// Mock implementation of RepositoryRepository for testing ViewModels
final class MockRepositoriesDataSource: RepositoriesDataSourceProtocol {
    var fetchRepositoriesResult: Result<[Repository], Error>?
    var searchRepositoriesResult: Result<[Repository], Error>?
    var fetchPopularRepositoriesResult: Result<[Repository], Error>?
    var fetchRepositoriesCalled = false
    var searchRepositoriesCalled = false
    var fetchPopularRepositoriesCalled = false
    var searchRepositoriesCallCount = 0
    var lastSearchLanguage: String?
    var lastSearchPage: Int?
    var lastSearchSortBy: String?
    var lastPopularPage: Int?
    var lastPopularSortBy: String?
    var lastForceRefresh: Bool?

    func fetchRepositories(sortBy: SortOption, forceRefresh: Bool) async throws -> [Repository] {
        self.fetchRepositoriesCalled = true
        self.lastForceRefresh = forceRefresh

        guard let result = self.fetchRepositoriesResult else {
            fatalError("fetchRepositoriesResult not set")
        }

        switch result {
        case .success(let repositories):
            return repositories
        case .failure(let error):
            throw error
        }
    }

    func searchRepositories(language: String, page: Int, sortBy: SortOption) async throws -> [Repository] {
        self.searchRepositoriesCalled = true
        self.searchRepositoriesCallCount += 1
        self.lastSearchLanguage = language
        self.lastSearchPage = page
        self.lastSearchSortBy = sortBy.apiValue  // Store as string for assertion

        guard let result = self.searchRepositoriesResult else {
            fatalError("searchRepositoriesResult not set")
        }

        switch result {
        case .success(let repositories):
            return repositories
        case .failure(let error):
            throw error
        }
    }

    func fetchPopularRepositories(page: Int, sortBy: SortOption) async throws -> [Repository] {
        self.fetchPopularRepositoriesCalled = true
        self.lastPopularPage = page
        self.lastPopularSortBy = sortBy.apiValue

        guard let result = self.fetchPopularRepositoriesResult else {
            fatalError("fetchPopularRepositoriesResult not set")
        }

        switch result {
        case .success(let repositories):
            return repositories
        case .failure(let error):
            throw error
        }
    }
}
