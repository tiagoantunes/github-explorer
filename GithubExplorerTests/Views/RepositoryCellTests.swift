//
//  RepositoryCellTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 22/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoryCellTests: XCTestCase {

    var sut: RepositoryCell!

    override func setUp() {
        super.setUp()
        self.sut = RepositoryCell(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    }

    override func tearDown() {
        self.sut = nil
        super.tearDown()
    }

    // MARK: - Configuration Tests

    func testConfigure_SetsAllProperties() {
        // GIVEN - A repository with all fields
        let repository = self.createMockRepository(
            name: "swift",
            ownerLogin: "apple",
            description: "The Swift Programming Language",
            stars: 65000
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - All labels should be set
        XCTAssertEqual(self.sut.nameLabel.text, "swift", "Name label should be set")
        XCTAssertEqual(self.sut.descriptionLabel.text, "The Swift Programming Language", "Description label should be set")
        XCTAssertEqual(self.sut.starsLabel.text, "⭐ 65.0k", "Stars label should be formatted with k suffix")
    }

    func testConfigure_NilDescription_ShowsPlaceholder() {
        // GIVEN - A repository with nil description
        let repository = self.createMockRepository(
            name: "test-repo",
            ownerLogin: "testuser",
            description: nil,
            stars: 100
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Description label should show placeholder
        XCTAssertEqual(self.sut.descriptionLabel.text, "No description available", "Description should show placeholder for nil")
    }

    func testConfigure_LargeStarsCount_FormatsCorrectly() {
        // GIVEN - A repository with large star count
        let repository = self.createMockRepository(
            name: "popular-repo",
            ownerLogin: "bigorg",
            description: "Very popular repository",
            stars: 1234567
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Stars should be formatted with k suffix
        XCTAssertEqual(self.sut.starsLabel.text, "⭐ 1234.6k", "Large star count should be formatted with k suffix")
    }

    func testConfigure_ZeroStars_DisplaysZero() {
        // GIVEN - A repository with zero stars
        let repository = self.createMockRepository(
            name: "new-repo",
            ownerLogin: "newuser",
            description: "Brand new repository",
            stars: 0
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Stars should show 0
        XCTAssertEqual(self.sut.starsLabel.text, "⭐ 0", "Zero stars should display as '⭐ 0'")
    }

    // MARK: - Long Text Tests

    func testConfigure_LongName_Truncates() {
        // GIVEN - A repository with very long name
        let longName = "this-is-a-very-long-repository-name-that-should-be-truncated-or-wrapped-properly"
        let repository = self.createMockRepository(
            name: longName,
            ownerLogin: "user",
            description: "Test",
            stars: 10
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Name should be set (UI will handle truncation)
        XCTAssertEqual(self.sut.nameLabel.text, longName, "Long name should be set")
        XCTAssertEqual(self.sut.nameLabel.numberOfLines, 2, "Name should be limited to 2 lines")
    }

    func testConfigure_LongDescription_Truncates() {
        // GIVEN - A repository with very long description
        let longDescription = String(repeating: "This is a very long description. ", count: 20)
        let repository = self.createMockRepository(
            name: "repo",
            ownerLogin: "user",
            description: longDescription,
            stars: 10
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Description should be set (UI will handle truncation to 3 lines)
        XCTAssertEqual(self.sut.descriptionLabel.text, longDescription, "Long description should be set")
        XCTAssertEqual(self.sut.descriptionLabel.numberOfLines, 3, "Description should be limited to 3 lines")
    }

    // MARK: - Avatar Image Tests

    func testConfigure_SetsAvatarURL() {
        // GIVEN - A repository with avatar URL
        let avatarURL = "https://avatars.githubusercontent.com/u/10639145"
        let repository = self.createMockRepositoryWithAvatarURL(
            name: "test",
            avatarURL: avatarURL
        )

        // WHEN - Configure cell
        self.sut.configure(with: repository)

        // THEN - Avatar image view should exist
        // Note: AsyncImage loads asynchronously, we can only verify component exists
        XCTAssertNotNil(self.sut.avatarImageView, "Avatar image view should exist")
    }

    // MARK: - Reuse Identifier Tests

    func testReuseIdentifier_IsSet() {
        // GIVEN - RepositoryCell class

        // THEN - Reuse identifier should be defined
        XCTAssertEqual(RepositoryCell.reuseIdentifier, "RepositoryCell", "Reuse identifier should match class name")
    }

    // MARK: - Helper Methods

    private func createMockRepository(
        name: String,
        ownerLogin: String,
        description: String?,
        stars: Int
    ) -> Repository {
        let owner = Owner(
            id: 1,
            login: ownerLogin,
            avatarUrl: "https://example.com/avatar.jpg"
        )

        return Repository(
            id: 1,
            name: name,
            fullName: "\(ownerLogin)/\(name)",
            description: description,
            owner: owner,
            stargazersCount: stars,
            forksCount: 100,
            language: "Swift",
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/\(ownerLogin)/\(name)"
        )
    }

    private func createMockRepositoryWithAvatarURL(name: String, avatarURL: String) -> Repository {
        let owner = Owner(
            id: 1,
            login: "testuser",
            avatarUrl: avatarURL
        )

        return Repository(
            id: 1,
            name: name,
            fullName: "testuser/\(name)",
            description: "Test repository",
            owner: owner,
            stargazersCount: 100,
            forksCount: 50,
            language: "Swift",
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/testuser/\(name)"
        )
    }
}
