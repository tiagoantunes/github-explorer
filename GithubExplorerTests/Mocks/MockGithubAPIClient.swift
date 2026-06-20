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
    var fetchPublicRepositoriesResult: Result<[Repository], Error>?
    var searchRepositoriesResult: Result<[Repository], Error>?
    var fetchPublicRepositoriesCalled = false
    var searchRepositoriesCalled = false
    var lastSearchLanguage: String?
    var lastSearchPage: Int?

    func fetchPublicRepositories(since: Int) async throws -> [Repository] {
        self.fetchPublicRepositoriesCalled = true

        guard let result = self.fetchPublicRepositoriesResult else {
            fatalError("fetchPublicRepositoriesResult not set")
        }

        switch result {
        case .success(let repositories):
            return repositories
        case .failure(let error):
            throw error
        }
    }

    func searchRepositories(language: String, page: Int) async throws -> [Repository] {
        self.searchRepositoriesCalled = true
        self.lastSearchLanguage = language
        self.lastSearchPage = page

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
}
