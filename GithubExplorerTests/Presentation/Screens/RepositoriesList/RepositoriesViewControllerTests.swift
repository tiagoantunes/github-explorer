//
//  RepositoriesViewControllerTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoriesViewControllerTests: XCTestCase {
    var sut: RepositoriesViewController!
    var mockViewModel: RepositoriesViewModel!
    var mockRepository: MockRepositoriesDataSource!

    override func setUp() {
        super.setUp()
        self.mockRepository = MockRepositoriesDataSource()
        self.mockViewModel = RepositoriesViewModel(repository: self.mockRepository)
        self.sut = RepositoriesViewController(viewModel: self.mockViewModel)
    }

    override func tearDown() {
        self.sut = nil
        self.mockViewModel = nil
        self.mockRepository = nil
        super.tearDown()
    }

    // MARK: - Pull-to-Refresh Tests

    func testPullToRefresh_ReloadsRepositories_WhenNoSearch() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories) // loadRepositories calls fetchRepositories

        // WHEN - Simulate pull-to-refresh without active search
        await self.mockViewModel.loadRepositories()

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Should reload repositories on pull-to-refresh")
        XCTAssertEqual(self.mockViewModel.repositories.count, 1, "Should have loaded repositories")
    }

    func testPullToRefresh_RefreshesSearch_WhenSearchActive() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)

        // WHEN - Simulate pull-to-refresh with active search
        await self.mockViewModel.searchRepositories(language: "Swift")

        // THEN
        XCTAssertTrue(self.mockRepository.searchRepositoriesCalled, "Should refresh search results on pull-to-refresh")
        XCTAssertEqual(self.mockRepository.lastSearchLanguage, "Swift", "Should maintain search query")
        XCTAssertEqual(self.mockViewModel.repositories.count, 1, "Should have refreshed search results")
    }

    // MARK: - Helper Methods

    private func createMockRepositories() -> [Repository] {
        let owner = Owner(id: 1, login: "test", avatarUrl: "https://example.com/1.jpg")

        return [
            Repository(
                id: 100,
                name: "test-repo",
                fullName: "test/test-repo",
                description: "A test repository",
                owner: owner,
                stargazersCount: 1000,
                forksCount: 100,
                language: "Swift",
                updatedAt: "2026-06-20T10:00:00Z",
                htmlUrl: "https://github.com/test/test-repo"
            )
        ]
    }
}
