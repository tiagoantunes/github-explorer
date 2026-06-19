//
//  RepositoriesViewModelTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoriesViewModelTests: XCTestCase {
    var sut: RepositoriesViewModel!
    var mockRepository: MockRepositoryRepository!

    override func setUp() {
        super.setUp()
        self.mockRepository = MockRepositoryRepository()
        self.sut = RepositoriesViewModel(repository: self.mockRepository)
    }

    override func tearDown() {
        self.sut = nil
        self.mockRepository = nil
        super.tearDown()
    }

    // MARK: - Load Repositories Tests

    func testLoadRepositories_Success() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories)

        // WHEN
        await self.sut.loadRepositories()

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Repository's fetchRepositories should be called")
        XCTAssertFalse(self.sut.isLoading, "isLoading should be false after completion")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have 2 repositories")
        XCTAssertNil(self.sut.errorMessage, "errorMessage should be nil on success")
        XCTAssertEqual(self.sut.repositories[0].name, "rails")
    }

    func testLoadRepositories_Failure_NetworkError() async {
        // GIVEN
        let expectedError = NetworkError.invalidResponse
        self.mockRepository.fetchRepositoriesResult = .failure(expectedError)

        // WHEN
        await self.sut.loadRepositories()

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Repository's fetchRepositories should be called")
        XCTAssertFalse(self.sut.isLoading, "isLoading should be false after completion")
        XCTAssertEqual(self.sut.repositories.count, 0, "Should have no repositories on error")
        XCTAssertNotNil(self.sut.errorMessage, "errorMessage should be set on failure")
        XCTAssertEqual(self.sut.errorMessage, "Invalid response from server")
    }

    func testLoadRepositories_Failure_RateLimitError() async {
        // GIVEN
        let resetTime = Date().addingTimeInterval(3600)
        let expectedError = NetworkError.rateLimitExceeded(resetTime: resetTime)
        self.mockRepository.fetchRepositoriesResult = .failure(expectedError)

        // WHEN
        await self.sut.loadRepositories()

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Repository's fetchRepositories should be called")
        XCTAssertFalse(self.sut.isLoading, "isLoading should be false after completion")
        XCTAssertNotNil(self.sut.errorMessage, "errorMessage should be set on rate limit error")
        XCTAssertTrue(self.sut.errorMessage?.contains("Rate limit exceeded") ?? false, "Error message should mention rate limit")
    }

    func testLoadRepositories_ClearsErrorOnSuccess() async {
        // GIVEN
        self.sut.errorMessage = "Previous error"
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories)

        // WHEN
        await self.sut.loadRepositories()

        // THEN
        XCTAssertNil(self.sut.errorMessage, "errorMessage should be cleared on successful load")
    }

    // MARK: - Search Repositories Tests

    func testSearchRepositories_Success() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)

        // WHEN
        await self.sut.searchRepositories(language: "Swift")

        // THEN
        XCTAssertTrue(self.mockRepository.searchRepositoriesCalled, "Repository's searchRepositories should be called")
        XCTAssertEqual(self.mockRepository.lastSearchLanguage, "Swift", "Should pass correct language parameter")
        XCTAssertFalse(self.sut.isLoading, "isLoading should be false after completion")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have 2 repositories")
        XCTAssertNil(self.sut.errorMessage, "errorMessage should be nil on success")
    }

    func testSearchRepositories_EmptyLanguage_LoadsAllRepositories() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories)

        // WHEN
        await self.sut.searchRepositories(language: "")

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Should call fetchRepositories for empty language")
        XCTAssertFalse(self.mockRepository.searchRepositoriesCalled, "Should not call searchRepositories for empty language")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have 2 repositories")
    }

    func testSearchRepositories_Failure() async {
        // GIVEN
        let expectedError = NetworkError.invalidResponse
        self.mockRepository.searchRepositoriesResult = .failure(expectedError)

        // WHEN
        await self.sut.searchRepositories(language: "Swift")

        // THEN
        XCTAssertTrue(self.mockRepository.searchRepositoriesCalled, "Repository's searchRepositories should be called")
        XCTAssertFalse(self.sut.isLoading, "isLoading should be false after completion")
        XCTAssertEqual(self.sut.repositories.count, 0, "Should have no repositories on error")
        XCTAssertNotNil(self.sut.errorMessage, "errorMessage should be set on failure")
    }

    // MARK: - Clear Error Tests

    func testClearError() {
        // GIVEN
        self.sut.errorMessage = "Some error"

        // WHEN
        self.sut.clearError()

        // THEN
        XCTAssertNil(self.sut.errorMessage, "errorMessage should be cleared")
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
                updatedAt: "2026-06-20T10:00:00Z",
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
                updatedAt: "2026-06-20T11:00:00Z",
                htmlUrl: "https://github.com/rust-lang/rust"
            )
        ]
    }
}
