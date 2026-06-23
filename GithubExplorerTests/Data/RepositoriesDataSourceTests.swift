//
//  RepositoriesDataSourceTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

// MARK: - Mock Cache

final class MockRepositoryCache: RepositoryCacheProtocol {
    var savedRepositories: [Repository]?
    var loadResult: [Repository]?
    var shouldReturnValid = false
    var clearCalled = false

    func save(_ repositories: [Repository], sortBy: SortOption) throws {
        self.savedRepositories = repositories
    }

    func load(sortBy: SortOption) throws -> [Repository]? {
        return self.loadResult
    }

    func clear() {
        self.clearCalled = true
        self.savedRepositories = nil
        self.loadResult = nil
    }

    func isCacheValid(sortBy: SortOption) -> Bool {
        return self.shouldReturnValid
    }
}

final class RepositoriesDataSourceTests: XCTestCase {
    var sut: RepositoriesDataSource!
    var mockAPIClient: MockGithubAPIClient!
    var mockCache: MockRepositoryCache!

    override func setUp() {
        super.setUp()
        self.mockAPIClient = MockGithubAPIClient()
        self.mockCache = MockRepositoryCache()
        self.sut = RepositoriesDataSource(apiClient: self.mockAPIClient, cache: self.mockCache)
    }

    override func tearDown() {
        self.sut = nil
        self.mockAPIClient = nil
        self.mockCache = nil
        super.tearDown()
    }

    // MARK: - Fetch Repositories Tests

    func testFetchRepositories_Success() async throws {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockAPIClient.fetchPopularRepositoriesResult = .success(mockRepositories)

        // WHEN
        let repositories = try await self.sut.fetchRepositories()

        // THEN
        XCTAssertTrue(self.mockAPIClient.fetchPopularRepositoriesCalled, "API client's fetchPopularRepositories should be called")
        XCTAssertEqual(repositories.count, 2, "Should return 2 repositories")
        XCTAssertEqual(repositories[0].name, "rails")
    }

    func testFetchRepositories_Failure() async {
        // GIVEN
        self.mockAPIClient.fetchPopularRepositoriesResult = .failure(NetworkError.invalidResponse)

        // WHEN/THEN
        do {
            _ = try await self.sut.fetchRepositories()
            XCTFail("Should throw error")
        } catch {
            XCTAssertTrue(self.mockAPIClient.fetchPopularRepositoriesCalled, "API client's fetchPopularRepositories should be called")
        }
    }

    // MARK: - Search Repositories Tests

    func testSearchRepositories_Success() async throws {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockAPIClient.searchRepositoriesResult = .success(mockRepositories)

        // WHEN
        let repositories = try await self.sut.searchRepositories(language: "Swift")

        // THEN
        XCTAssertTrue(self.mockAPIClient.searchRepositoriesCalled, "API client's searchRepositories should be called")
        XCTAssertEqual(self.mockAPIClient.lastSearchLanguage, "Swift", "Should pass correct language parameter")
        XCTAssertEqual(repositories.count, 2, "Should return 2 repositories")
    }

    func testSearchRepositories_Failure() async {
        // GIVEN
        self.mockAPIClient.searchRepositoriesResult = .failure(NetworkError.rateLimitExceeded(resetTime: Date()))

        // WHEN/THEN
        do {
            _ = try await self.sut.searchRepositories(language: "Swift")
            XCTFail("Should throw error")
        } catch {
            XCTAssertTrue(self.mockAPIClient.searchRepositoriesCalled, "API client's searchRepositories should be called")
        }
    }

    // MARK: - Helper Methods

    private func createMockRepositories() -> [Repository] {
        let owner1 = Owner(id: 1, login: "rails", avatarUrl: "https://example.com/1.jpg")
        let owner2 = Owner(id: 2, login: "rust-lang", avatarUrl: "https://example.com/2.jpg")

        return [
            Repository(
                id: 100,
                name: "rails",
                fullName: "rails/rails",
                description: "Ruby on Rails",
                owner: owner1,
                stargazersCount: 55000,
                forksCount: 21000,
                language: "Ruby",
                updatedAt: "2026-06-19T10:00:00Z",
                htmlUrl: "https://github.com/rails/rails"
            ),
            Repository(
                id: 200,
                name: "rust",
                fullName: "rust-lang/rust",
                description: "The Rust Programming Language",
                owner: owner2,
                stargazersCount: 95000,
                forksCount: 12000,
                language: "Rust",
                updatedAt: "2026-06-19T11:00:00Z",
                htmlUrl: "https://github.com/rust-lang/rust"
            )
        ]
    }
}
