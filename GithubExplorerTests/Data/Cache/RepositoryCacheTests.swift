//
//  RepositoryCacheTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoryCacheTests: XCTestCase {
    var sut: RepositoryCache!
    var mockUserDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        // Use a unique suite name for isolated testing
        self.mockUserDefaults = UserDefaults(suiteName: "test_cache")!
        self.mockUserDefaults.removePersistentDomain(forName: "test_cache")
        self.sut = RepositoryCache(userDefaults: self.mockUserDefaults)
    }

    override func tearDown() {
        self.mockUserDefaults.removePersistentDomain(forName: "test_cache")
        self.sut = nil
        self.mockUserDefaults = nil
        super.tearDown()
    }

    // MARK: - Save Tests

    func testSave_StoresRepositories() throws {
        // GIVEN
        let repositories = self.createMockRepositories()

        // WHEN
        try self.sut.save(repositories, sortBy: .stars)

        // THEN
        let loaded = try self.sut.load(sortBy: .stars)
        XCTAssertEqual(loaded?.count, 2, "Should save and load 2 repositories")
        XCTAssertEqual(loaded?.first?.id, 1, "Should preserve repository data")
    }

    // MARK: - Load Tests

    func testLoad_ReturnsNil_WhenNoCachedData() throws {
        // WHEN
        let loaded = try self.sut.load(sortBy: .stars)

        // THEN
        XCTAssertNil(loaded, "Should return nil when no data cached")
    }

    func testLoad_ReturnsNil_WhenCacheExpired() throws {
        // GIVEN
        let repositories = self.createMockRepositories()
        try self.sut.save(repositories, sortBy: .stars)

        // Manually set timestamp to 2 hours ago
        let expiredDate = Date().addingTimeInterval(-7200)
        self.mockUserDefaults.set(expiredDate, forKey: "cache_timestamp_stars")

        // WHEN
        let loaded = try self.sut.load(sortBy: .stars)

        // THEN
        XCTAssertNil(loaded, "Should return nil when cache expired")
    }

    func testLoad_ReturnsData_WhenCacheValid() throws {
        // GIVEN
        let repositories = self.createMockRepositories()
        try self.sut.save(repositories, sortBy: .stars)

        // WHEN
        let loaded = try self.sut.load(sortBy: .stars)

        // THEN
        XCTAssertNotNil(loaded, "Should return data when cache is valid")
        XCTAssertEqual(loaded?.count, 2, "Should return correct number of repositories")
    }

    // MARK: - Clear Tests

    func testClear_RemovesAllCachedData() throws {
        // GIVEN
        let repositories = self.createMockRepositories()
        try self.sut.save(repositories, sortBy: .stars)
        try self.sut.save(repositories, sortBy: .forks)

        // WHEN
        self.sut.clear()

        // THEN
        let loadedStars = try self.sut.load(sortBy: .stars)
        let loadedForks = try self.sut.load(sortBy: .forks)
        XCTAssertNil(loadedStars, "Should return nil after clearing cache")
        XCTAssertNil(loadedForks, "Should return nil after clearing cache")
    }

    // MARK: - Cache Validity Tests

    func testIsCacheValid_ReturnsFalse_WhenNoTimestamp() {
        // WHEN
        let isValid = self.sut.isCacheValid(sortBy: .stars)

        // THEN
        XCTAssertFalse(isValid, "Should return false when no timestamp exists")
    }

    func testIsCacheValid_ReturnsFalse_WhenExpired() {
        // GIVEN
        let expiredDate = Date().addingTimeInterval(-7200) // 2 hours ago
        self.mockUserDefaults.set(expiredDate, forKey: "cache_timestamp_stars")

        // WHEN
        let isValid = self.sut.isCacheValid(sortBy: .stars)

        // THEN
        XCTAssertFalse(isValid, "Should return false when cache expired")
    }

    func testIsCacheValid_ReturnsTrue_WhenValid() {
        // GIVEN
        let recentDate = Date().addingTimeInterval(-1800) // 30 minutes ago
        self.mockUserDefaults.set(recentDate, forKey: "cache_timestamp_stars")

        // WHEN
        let isValid = self.sut.isCacheValid(sortBy: .stars)

        // THEN
        XCTAssertTrue(isValid, "Should return true when cache is within expiry")
    }

    // MARK: - Helper Methods

    private func createMockRepositories() -> [Repository] {
        let owner = Owner(id: 1, login: "test", avatarUrl: "https://example.com/avatar.jpg")

        return [
            Repository(
                id: 1,
                name: "repo1",
                fullName: "test/repo1",
                description: "Test repository 1",
                owner: owner,
                stargazersCount: 100,
                forksCount: 10,
                language: "Swift",
                updatedAt: "2026-06-20T10:00:00Z",
                htmlUrl: "https://github.com/test/repo1"
            ),
            Repository(
                id: 2,
                name: "repo2",
                fullName: "test/repo2",
                description: "Test repository 2",
                owner: owner,
                stargazersCount: 200,
                forksCount: 20,
                language: "Rust",
                updatedAt: "2026-06-20T11:00:00Z",
                htmlUrl: "https://github.com/test/repo2"
            )
        ]
    }
}
