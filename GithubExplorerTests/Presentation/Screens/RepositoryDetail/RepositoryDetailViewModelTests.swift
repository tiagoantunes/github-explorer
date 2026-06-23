//
//  RepositoryDetailViewModelTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoryDetailViewModelTests: XCTestCase {
    var sut: RepositoryDetailViewModel!
    var mockRepository: Repository!

    override func setUp() {
        super.setUp()
        self.mockRepository = self.createMockRepository()
        self.sut = RepositoryDetailViewModel(repository: self.mockRepository)
    }

    override func tearDown() {
        self.sut = nil
        self.mockRepository = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_SetsRepository() {
        // THEN
        XCTAssertEqual(self.sut.repository.id, self.mockRepository.id)
        XCTAssertEqual(self.sut.repository.name, self.mockRepository.name)
    }

    // MARK: - ViewState Tests

    func testViewState_ReturnsContentState() {
        // WHEN
        let viewState = self.sut.viewState

        // THEN
        if case .content(let content) = viewState {
            XCTAssertEqual(content.repository.id, self.mockRepository.id)
            XCTAssertEqual(content.repository.name, self.mockRepository.name)
        } else {
            XCTFail("Expected content state")
        }
    }

    // MARK: - Formatted Stars Tests

    func testFormattedStars_FormatsNumberWithSeparator() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 67000,
            forksCount: 1000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertFalse(content.formattedStars.isEmpty, "Should format number")
        XCTAssertTrue(content.formattedStars.contains("67"), "Should contain the number 67")
        XCTAssertNotEqual(content.formattedStars, "67000", "Should have thousands separator")
    }

    func testFormattedStars_HandlesSmallNumbers() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 42,
            forksCount: 1000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertEqual(content.formattedStars, "42", "Should format small numbers without commas")
    }

    // MARK: - Formatted Forks Tests

    func testFormattedForks_FormatsNumberWithSeparator() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 1000,
            forksCount: 10000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertFalse(content.formattedForks.isEmpty, "Should format number")
        XCTAssertTrue(content.formattedForks.contains("10"), "Should contain the number 10")
        XCTAssertNotEqual(content.formattedForks, "10000", "Should have thousands separator")
    }

    // MARK: - Formatted Date Tests

    func testFormattedDate_FormatsISO8601Date() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 1000,
            forksCount: 1000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertFalse(content.formattedDate.isEmpty, "Should format date string")
        XCTAssertNotEqual(content.formattedDate, "2026-06-20T12:00:00Z", "Should not return raw ISO8601 string")
        XCTAssertTrue(content.formattedDate.contains("2026"), "Should contain year")
    }

    func testFormattedDate_HandlesInvalidDate() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 1000,
            forksCount: 1000,
            language: "Swift",
            updatedAt: "invalid-date",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertEqual(content.formattedDate, "invalid-date", "Should return original string if parsing fails")
    }

    // MARK: - Language Display Tests

    func testLanguageDisplay_ReturnsLanguage() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 1000,
            forksCount: 1000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertEqual(content.languageDisplay, "Swift", "Should return repository language")
    }

    func testLanguageDisplay_HandlesNilLanguage() {
        // GIVEN
        let repository = Repository(
            id: 1,
            name: "test",
            fullName: "test/test",
            description: "Test",
            owner: Owner(id: 1, login: "test", avatarUrl: "https://example.com"),
            stargazersCount: 1000,
            forksCount: 1000,
            language: nil,
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/test/test"
        )
        let viewModel = RepositoryDetailViewModel(repository: repository)

        // WHEN
        guard case .content(let content) = viewModel.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertEqual(content.languageDisplay, "Unknown", "Should return 'Unknown' for nil language")
    }

    // MARK: - UI Strings Tests

    func testContentState_ContainsAllUIStrings() {
        // WHEN
        guard case .content(let content) = self.sut.viewState else {
            XCTFail("Expected content state")
            return
        }

        // THEN
        XCTAssertEqual(content.descriptionTitle, "Description")
        XCTAssertEqual(content.statisticsTitle, "Statistics")
        XCTAssertEqual(content.starsTitle, "Stars")
        XCTAssertEqual(content.forksTitle, "Forks")
        XCTAssertEqual(content.detailsTitle, "Details")
        XCTAssertEqual(content.languageTitle, "Language")
        XCTAssertEqual(content.lastUpdatedTitle, "Last Updated")
        XCTAssertEqual(content.viewOnGithubTitle, "View on GitHub")
    }

    // MARK: - Helper Methods

    private func createMockRepository() -> Repository {
        let owner = Owner(id: 1, login: "apple", avatarUrl: "https://example.com/avatar.jpg")

        return Repository(
            id: 123,
            name: "swift",
            fullName: "apple/swift",
            description: "The Swift Programming Language",
            owner: owner,
            stargazersCount: 67000,
            forksCount: 10000,
            language: "Swift",
            updatedAt: "2026-06-20T12:00:00Z",
            htmlUrl: "https://github.com/apple/swift"
        )
    }
}
