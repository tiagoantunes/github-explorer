//
//  MockGithubAPIClient.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation
@testable import GithubExplorer

/// Mock implementation of GithubAPIClient for testing
final class MockGithubAPIClient: GithubAPIClientProtocol {
    var searchRepositoriesResult: Result<[Repository], Error>?
    var fetchPopularRepositoriesResult: Result<[Repository], Error>?
    var searchRepositoriesCalled = false
    var fetchPopularRepositoriesCalled = false
    var lastSearchLanguage: String?
    var lastSearchPage: Int?
    var lastSearchSortBy: String?
    var lastPopularPage: Int?
    var lastPopularSortBy: String?

    func searchRepositories(language: String, page: Int, sortBy: String) async throws -> [Repository] {
        self.searchRepositoriesCalled = true
        self.lastSearchLanguage = language
        self.lastSearchPage = page
        self.lastSearchSortBy = sortBy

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

    func fetchPopularRepositories(page: Int, sortBy: String) async throws -> [Repository] {
        self.fetchPopularRepositoriesCalled = true
        self.lastPopularPage = page
        self.lastPopularSortBy = sortBy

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
