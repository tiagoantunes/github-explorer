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
    var mockRepository: MockRepositoriesDataSource!

    override func setUp() {
        super.setUp()
        self.mockRepository = MockRepositoriesDataSource()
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
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories) // Empty search calls fetchRepositories

        // WHEN
        await self.sut.searchRepositories(language: "")

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Should call fetchRepositories for empty language")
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

    // MARK: - Retry Tests

    func testRetry_WithActiveSearch_RetriesSearch() async {
        // GIVEN - Setup successful first search
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)
        await self.sut.searchRepositories(language: "Swift")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have initial results")

        // Simulate search failure
        self.mockRepository.searchRepositoriesResult = .failure(NetworkError.invalidResponse)
        await self.sut.searchRepositories(language: "Swift")
        XCTAssertEqual(self.sut.repositories.count, 0, "Should clear results on error")
        XCTAssertNotNil(self.sut.errorMessage, "Should have error message")

        // WHEN - Retry after error
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)
        await self.sut.retry()

        // THEN
        XCTAssertEqual(self.mockRepository.lastSearchLanguage, "Swift", "Should retry with same language")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have results after retry")
    }

    func testRetry_WithoutActiveSearch_LoadsPopularRepos() async {
        // GIVEN - No active search, just error on initial load
        self.mockRepository.fetchRepositoriesResult = .failure(NetworkError.invalidResponse)
        await self.sut.loadRepositories()
        XCTAssertEqual(self.sut.repositories.count, 0, "Should have no results on error")
        XCTAssertNotNil(self.sut.errorMessage, "Should have error message")

        // WHEN - Retry
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories)
        await self.sut.retry()

        // THEN
        XCTAssertTrue(self.mockRepository.fetchRepositoriesCalled, "Should call fetchRepositories for popular repos")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should have results after retry")
    }

    // MARK: - Pagination Tests

    func testLoadMoreRepositories_Success() async {
        // GIVEN
        let firstPageRepositories = self.createMockRepositories()

        // Setup first page with 30 items to enable loadMore
        let fullFirstPage = Array(repeating: firstPageRepositories, count: 15).flatMap { $0 }
        self.mockRepository.searchRepositoriesResult = .success(fullFirstPage)
        await self.sut.searchRepositories(language: "Swift")

        XCTAssertEqual(self.mockRepository.lastSearchPage, 1, "First page should be 1")
        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more after full page")

        // WHEN - Load second page (also full to keep canLoadMore true)
        let fullSecondPage = Array(repeating: self.createSecondPageRepositories(), count: 15).flatMap { $0 }
        self.mockRepository.searchRepositoriesResult = .success(fullSecondPage)
        await self.sut.loadMoreRepositories()

        // THEN
        XCTAssertEqual(self.sut.repositories.count, fullFirstPage.count + fullSecondPage.count, "Should have appended second page repositories")
        XCTAssertEqual(self.mockRepository.lastSearchPage, 2, "Should request page 2")

        // Verify pagination state is idle (not loading) since we got full page
        if case .content(_, let pagination) = self.sut.viewState {
            XCTAssertEqual(pagination, .idle, "Pagination should be idle after completion with full page")
        } else {
            XCTFail("Expected content state with pagination")
        }
    }

    func testLoadMoreRepositories_PreventsDuplicates() async {
        // GIVEN
        let firstPageRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(firstPageRepositories)
        await self.sut.searchRepositories(language: "Swift")

        // WHEN - Try to load same repositories again
        self.mockRepository.searchRepositoriesResult = .success(firstPageRepositories)
        await self.sut.loadMoreRepositories()

        // THEN
        XCTAssertEqual(self.sut.repositories.count, 2, "Should not add duplicates")
    }

    func testLoadMoreRepositories_StopsWhenNoMoreResults() async {
        // GIVEN
        let firstPageRepositories = Array(repeating: self.createMockRepositories()[0], count: 30)
        let lastPageRepositories = [self.createMockRepositories()[1]] // Only 1 item

        self.mockRepository.searchRepositoriesResult = .success(firstPageRepositories)
        await self.sut.searchRepositories(language: "Swift")
        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more after full page")

        // WHEN - Load incomplete page
        self.mockRepository.searchRepositoriesResult = .success(lastPageRepositories)
        await self.sut.loadMoreRepositories()

        // THEN
        XCTAssertFalse(self.sut.canLoadMore, "Should stop loading when page has fewer items")
    }

    func testLoadMoreRepositories_DoesNotLoadWhenAlreadyLoading() async {
        // GIVEN
        let fullPage = Array(repeating: self.createMockRepositories(), count: 15).flatMap { $0 }
        self.mockRepository.searchRepositoriesResult = .success(fullPage)
        await self.sut.searchRepositories(language: "Swift")

        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more")

        // WHEN - Try to load more while isLoadingMore is true (simulate concurrent calls)
        async let task1 = self.sut.loadMoreRepositories()
        async let task2 = self.sut.loadMoreRepositories()

        await task1
        await task2

        // THEN - Should only load once due to isLoadingMore guard
        // Since both calls are nearly simultaneous, one should be blocked
        XCTAssertTrue(self.mockRepository.lastSearchPage == 2, "Should increment to page 2")
    }

    func testLoadMoreRepositories_HandlesFailureGracefully() async {
        // GIVEN - Need full page (30 items) to enable loadMore
        let fullPage = Array(repeating: self.createMockRepositories(), count: 15).flatMap { $0 }
        self.mockRepository.searchRepositoriesResult = .success(fullPage)
        await self.sut.searchRepositories(language: "Swift")

        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more after full page")

        // WHEN - Pagination fails
        self.mockRepository.searchRepositoriesResult = .failure(NetworkError.networkError(NSError(domain: "", code: -1)))
        await self.sut.loadMoreRepositories()

        // THEN - canLoadMore should remain true so footer stays visible for retry
        XCTAssertTrue(self.sut.canLoadMore, "Should keep canLoadMore true so footer remains visible")
        XCTAssertNil(self.sut.errorMessage, "Should not set main error message for pagination failures")
    }

    func testSearchRepositories_ResetsPageState() async {
        // GIVEN
        let fullPage = Array(repeating: self.createMockRepositories(), count: 15).flatMap { $0 }
        self.mockRepository.searchRepositoriesResult = .success(fullPage)

        // First search
        await self.sut.searchRepositories(language: "Swift")
        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more")
        await self.sut.loadMoreRepositories()
        XCTAssertEqual(self.mockRepository.lastSearchPage, 2, "Should be on page 2")

        // WHEN - New search
        await self.sut.searchRepositories(language: "Rust")

        // THEN
        XCTAssertEqual(self.mockRepository.lastSearchPage, 1, "Should reset to page 1 on new search")
    }

    // MARK: - Sort Tests

    func testChangeSortOption_ReloadsWithNewSort() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)
        await self.sut.searchRepositories(language: "Swift")

        XCTAssertEqual(self.mockRepository.lastSearchSortBy, "stars", "Default sort should be stars")

        // WHEN - Change to forks sort
        await self.sut.changeSortOption(.forks)

        // THEN
        XCTAssertEqual(self.sut.currentSortOption, .forks, "Sort option should update")
        XCTAssertEqual(self.mockRepository.lastSearchSortBy, "forks", "Should search with forks sort")
        XCTAssertEqual(self.sut.repositories.count, 2, "Should reload repositories")
    }

    func testChangeSortOption_SameOption_DoesNotReload() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)
        await self.sut.searchRepositories(language: "Swift")

        let initialCallCount = self.mockRepository.searchRepositoriesCallCount

        // WHEN - Change to same sort option
        await self.sut.changeSortOption(.stars)

        // THEN
        XCTAssertEqual(self.mockRepository.searchRepositoriesCallCount, initialCallCount, "Should not reload if sort unchanged")
    }

    func testChangeSortOption_PersistsAcrossSearches() async {
        // GIVEN
        let mockRepositories = self.createMockRepositories()
        self.mockRepository.fetchRepositoriesResult = .success(mockRepositories)
        self.mockRepository.searchRepositoriesResult = .success(mockRepositories)

        // Change to updated sort (will call loadRepositories since no search active)
        await self.sut.changeSortOption(.updated)
        XCTAssertEqual(self.sut.currentSortOption, .updated)

        // WHEN - Search with different language
        await self.sut.searchRepositories(language: "Rust")

        // THEN
        XCTAssertEqual(self.mockRepository.lastSearchSortBy, "updated", "Sort should persist across searches")
    }

    // MARK: - Pull-to-Refresh (Force Refresh) Tests

    func testLoadRepositories_ForceRefresh_WithExistingData_KeepsCanLoadMore() async {
        // GIVEN - Initial load succeeded with full page
        let fullPage = Array(repeating: self.createMockRepositories(), count: 15).flatMap { $0 }
        self.mockRepository.fetchRepositoriesResult = .success(fullPage)
        await self.sut.loadRepositories()

        XCTAssertEqual(self.sut.repositories.count, 30, "Should have initial data")
        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more after initial load")

        // WHEN - Force refresh fails
        self.mockRepository.fetchRepositoriesResult = .failure(NetworkError.invalidResponse)
        await self.sut.loadRepositories(forceRefresh: true)

        // THEN - Should keep existing data and canLoadMore true
        XCTAssertEqual(self.sut.repositories.count, 30, "Should keep existing data on force refresh failure")
        XCTAssertTrue(self.sut.canLoadMore, "Should keep canLoadMore true so pagination retry works")
        XCTAssertNotNil(self.sut.errorMessage, "Should show error message for force refresh failure")
    }

    func testLoadRepositories_InitialLoad_Failure_KeepsCanLoadMore() async {
        // GIVEN - Initial load with no existing data
        self.mockRepository.fetchRepositoriesResult = .failure(NetworkError.invalidResponse)

        // WHEN - Initial load fails
        await self.sut.loadRepositories()

        // THEN - Should keep canLoadMore true so footer shows for retry
        XCTAssertEqual(self.sut.repositories.count, 0, "Should have no data on initial load failure")
        XCTAssertTrue(self.sut.canLoadMore, "Should keep canLoadMore true so footer shows")
        XCTAssertNotNil(self.sut.errorMessage, "Should show error message")
    }

    func testSearchRepositories_Failure_KeepsCanLoadMore() async {
        // GIVEN
        self.mockRepository.searchRepositoriesResult = .failure(NetworkError.invalidResponse)

        // WHEN - Search fails
        await self.sut.searchRepositories(language: "Swift")

        // THEN - Should keep canLoadMore true so footer shows for retry
        XCTAssertEqual(self.sut.repositories.count, 0, "Should have no data on search failure")
        XCTAssertTrue(self.sut.canLoadMore, "Should keep canLoadMore true so footer shows")
        XCTAssertNotNil(self.sut.errorMessage, "Should show error message")
    }

    func testPaginationRetry_AfterForceRefreshFailure_StillWorks() async {
        // GIVEN - Initial load succeeded, then pagination succeeded
        let firstPage = Array(repeating: self.createMockRepositories(), count: 15).flatMap { $0 }
        let secondPage = Array(repeating: self.createSecondPageRepositories(), count: 15).flatMap { $0 }

        self.mockRepository.fetchRepositoriesResult = .success(firstPage)
        await self.sut.loadRepositories()
        XCTAssertEqual(self.sut.repositories.count, 30, "Should have first page")
        XCTAssertTrue(self.sut.canLoadMore, "Should be able to load more")

        self.mockRepository.searchRepositoriesResult = .success(secondPage)
        await self.sut.loadMoreRepositories()
        XCTAssertEqual(self.sut.repositories.count, 60, "Should have appended second page")
        XCTAssertTrue(self.sut.canLoadMore, "Should still be able to load more after full second page")

        // WHEN - Force refresh fails (simulating pull-to-refresh offline)
        self.mockRepository.fetchRepositoriesResult = .failure(NetworkError.networkError(NSError(domain: "", code: -1009)))
        await self.sut.loadRepositories(forceRefresh: true)

        // THEN - Should keep data and canLoadMore for pagination retry
        XCTAssertEqual(self.sut.repositories.count, 60, "Should keep existing data")
        XCTAssertTrue(self.sut.canLoadMore, "Pagination retry should still work after force refresh failure")
        XCTAssertNotNil(self.sut.errorMessage, "Should show force refresh error")

        // AND - Pagination retry should work (force refresh resets currentPage to 1, so next load is page 2)
        // Note: After force refresh failure, pagination state is reset, so we reload from page 2
        // But this will load the same page 2 we already have, so duplicates will be filtered out
        let secondPageRetry = secondPage // Same page 2 data
        self.mockRepository.searchRepositoriesResult = .success(secondPageRetry)
        await self.sut.loadMoreRepositories()
        // After deduplication, we should still have 60 repos (no new ones added due to duplicates)
        XCTAssertEqual(self.sut.repositories.count, 60, "Should filter duplicates when reloading same page")
        XCTAssertTrue(self.sut.canLoadMore, "Should still be able to load more after full page")
        // Note: errorMessage from force refresh failure persists until next full reload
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

    private func createSecondPageRepositories() -> [Repository] {
        let owner3 = Owner(id: 3, login: "golang", avatarUrl: "https://example.com/3.jpg")
        let owner4 = Owner(id: 4, login: "python", avatarUrl: "https://example.com/4.jpg")

        return [
            Repository(
                id: 300,
                name: "go",
                fullName: "golang/go",
                description: "The Go Programming Language",
                owner: owner3,
                stargazersCount: 120000,
                forksCount: 18000,
                language: "Go",
                updatedAt: "2026-06-21T10:00:00Z",
                htmlUrl: "https://github.com/golang/go"
            ),
            Repository(
                id: 400,
                name: "python",
                fullName: "python/cpython",
                description: "The Python Programming Language",
                owner: owner4,
                stargazersCount: 60000,
                forksCount: 29000,
                language: "Python",
                updatedAt: "2026-06-21T11:00:00Z",
                htmlUrl: "https://github.com/python/cpython"
            )
        ]
    }
}
