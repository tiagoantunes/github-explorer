//
//  RepositoriesViewModel.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

// MARK: - View State Protocol

/// Generic view state for list screens
enum ViewState<Content> {
    case loading
    case content(Content)
    case empty(EmptyState)
    case error(ErrorState)

    struct EmptyState {
        let title: String
        let message: String
        let iconName: String
    }

    struct ErrorState {
        let title: String
        let message: String
        let iconName: String
        let canRetry: Bool
    }
}

/// Protocol for ViewModels that provide view state
protocol ViewStateProvider {
    associatedtype Content
    var viewState: ViewState<Content> { get }
}

// MARK: - ViewModel

/// ViewModel for the repositories list screen using @Observable macro (iOS 17+)
@Observable
final class RepositoriesViewModel: ViewStateProvider {
    typealias Content = [Repository]

    var repositories: [Repository] = []
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?
    var paginationError: String?

    private let repository: RepositoryRepositoryProtocol
    private var currentPage = 1
    private var currentSearchLanguage: String?
    private(set) var canLoadMore = true
    private(set) var currentSortOption: SortOption = .stars

    /// Whether we should trigger automatic load more (no error, can load more, not already loading)
    var shouldLoadMore: Bool {
        return self.canLoadMore && !self.isLoadingMore && !self.isLoading && self.paginationError == nil
    }

    /// Whether the pagination footer should be visible (loading or error state)
    var showPaginationFooter: Bool {
        return self.isLoadingMore || self.paginationError != nil
    }

    // MARK: - View State

    /// Computed property that determines the current view state
    var viewState: ViewState<[Repository]> {
        if isLoading && repositories.isEmpty {
            return .loading
        }

        if let errorMessage = errorMessage, repositories.isEmpty {
            return .error(ViewState.ErrorState(
                title: "Something Went Wrong",
                message: errorMessage,
                iconName: "exclamationmark.triangle.fill",
                canRetry: true
            ))
        }

        if repositories.isEmpty {
            return .empty(ViewState.EmptyState(
                title: "No Repositories Found",
                message: "Try searching for a different programming language",
                iconName: "magnifyingglass"
            ))
        }

        return .content(repositories)
    }

    init(repository: RepositoryRepositoryProtocol) {
        self.repository = repository
    }

    /// Loads popular repositories from Github with caching
    /// - Parameter forceRefresh: If true, bypasses cache and fetches fresh data
    @MainActor
    func loadRepositories(forceRefresh: Bool = false) async {
        Logger.info("Loading popular repositories (with cache support), sortBy=\(self.currentSortOption.apiValue), forceRefresh=\(forceRefresh)", log: Logger.viewModel)
        self.isLoading = true
        self.errorMessage = nil
        self.currentPage = 1
        self.currentSearchLanguage = "" // Empty string means load popular repos
        self.canLoadMore = true

        defer { self.isLoading = false }

        do {
            // Use fetchRepositories() which has cache support for all sort options
            self.repositories = try await self.repository.fetchRepositories(sortBy: self.currentSortOption, forceRefresh: forceRefresh)
            self.canLoadMore = self.repositories.count >= 30
            Logger.info("Loaded \(self.repositories.count) popular repositories", log: Logger.viewModel)
        } catch let error as NetworkError {
            Logger.error("Failed to load repositories", error: error, log: Logger.viewModel)
            self.repositories = [] // Clear results on error
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        } catch {
            Logger.error("Failed to load repositories", error: error, log: Logger.viewModel)
            self.repositories = [] // Clear results on error
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        }
    }

    /// Searches repositories by programming language
    /// - Parameter language: The programming language to filter by
    @MainActor
    func searchRepositories(language: String) async {
        guard !language.isEmpty else {
            Logger.debug("Empty search language, loading popular repositories instead", log: Logger.viewModel)
            await self.loadRepositories()
            return
        }

        Logger.info("Searching repositories for language: '\(language)'", log: Logger.viewModel)
        self.isLoading = true
        self.errorMessage = nil
        self.currentPage = 1
        self.currentSearchLanguage = language
        self.canLoadMore = true

        defer { self.isLoading = false }

        do {
            self.repositories = try await self.repository.searchRepositories(language: language, page: 1, sortBy: self.currentSortOption)
            Logger.info("Search completed: found \(self.repositories.count) repositories for '\(language)'", log: Logger.viewModel)
            // Github API returns max 1000 results (100 pages * 10 items), but we limit to reasonable amount
            self.canLoadMore = self.repositories.count >= 30
        } catch let error as NetworkError {
            Logger.error("Search failed for language '\(language)'", error: error, log: Logger.viewModel)
            self.repositories = [] // Clear results on error
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        } catch {
            Logger.error("Search failed for language '\(language)'", error: error, log: Logger.viewModel)
            self.repositories = [] // Clear results on error
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        }
    }

    /// Loads more repositories (next page)
    @MainActor
    func loadMoreRepositories() async {
        guard !self.isLoadingMore, !self.isLoading, self.canLoadMore else {
            Logger.debug("Skipping loadMore: isLoadingMore=\(self.isLoadingMore), isLoading=\(self.isLoading), canLoadMore=\(self.canLoadMore)", log: Logger.viewModel)
            return
        }

        self.isLoadingMore = true
        defer { self.isLoadingMore = false }

        self.currentPage += 1
        Logger.info("Loading more repositories: page=\(self.currentPage)", log: Logger.viewModel)

        do {
            let newRepositories: [Repository]
            if let searchLanguage = self.currentSearchLanguage, !searchLanguage.isEmpty {
                // Searching by language
                Logger.debug("Loading more for search: '\(searchLanguage)'", log: Logger.viewModel)
                newRepositories = try await self.repository.searchRepositories(language: searchLanguage, page: self.currentPage, sortBy: self.currentSortOption)
            } else {
                // Loading popular repos (initial screen)
                Logger.debug("Loading more popular repositories", log: Logger.viewModel)
                newRepositories = try await self.repository.searchRepositories(language: "stars:>1000", page: self.currentPage, sortBy: self.currentSortOption)
            }

            Logger.info("Loaded \(newRepositories.count) repositories on page \(self.currentPage)", log: Logger.viewModel)

            // If we got fewer than expected, we've reached the end
            if newRepositories.count < 30 {
                Logger.info("Reached end of results (got \(newRepositories.count) < 30)", log: Logger.viewModel)
                self.canLoadMore = false
            }

            // Avoid duplicates
            let newUniqueRepositories = newRepositories.filter { newRepo in
                !self.repositories.contains(where: { $0.id == newRepo.id })
            }

            let duplicatesCount = newRepositories.count - newUniqueRepositories.count
            if duplicatesCount > 0 {
                Logger.debug("Filtered out \(duplicatesCount) duplicate repositories", log: Logger.viewModel)
            }

            self.repositories.append(contentsOf: newUniqueRepositories)
            Logger.info("Total repositories after pagination: \(self.repositories.count)", log: Logger.viewModel)

        } catch let error as NetworkError {
            // Store pagination error for display
            Logger.error("Pagination failed on page \(self.currentPage)", error: error, log: Logger.viewModel)
            self.paginationError = error.localizedDescription
            self.currentPage -= 1 // Rollback page increment so retry works
        } catch {
            Logger.error("Pagination failed on page \(self.currentPage)", error: error, log: Logger.viewModel)
            self.paginationError = error.localizedDescription
            self.currentPage -= 1 // Rollback page increment so retry works
        }
    }

    /// Clears any error messages
    func clearError() {
        self.errorMessage = nil
    }

    /// Clears pagination error
    func clearPaginationError() {
        self.paginationError = nil
    }

    /// Retries loading more repositories after a pagination error
    @MainActor
    func retryLoadMore() async {
        Logger.info("Retrying pagination after error", log: Logger.viewModel)
        self.paginationError = nil
        await self.loadMoreRepositories()
    }

    /// Retries the last operation (search or load)
    @MainActor
    func retry() async {
        Logger.info("Retrying last operation", log: Logger.viewModel)

        if let searchLanguage = self.currentSearchLanguage, !searchLanguage.isEmpty {
            // Retry last search
            await self.searchRepositories(language: searchLanguage)
        } else {
            // Retry loading popular repositories
            await self.loadRepositories()
        }
    }

    /// Changes the sort option and reloads data
    @MainActor
    func changeSortOption(_ sortOption: SortOption) async {
        guard sortOption != self.currentSortOption else {
            Logger.debug("Sort option unchanged: \(sortOption.displayName)", log: Logger.viewModel)
            return
        }

        Logger.info("Changing sort option to: \(sortOption.displayName)", log: Logger.viewModel)
        self.currentSortOption = sortOption

        // Reload with new sort option
        // (loadRepositories/searchRepositories will set isLoading = true)
        if let searchLanguage = self.currentSearchLanguage, !searchLanguage.isEmpty {
            await self.searchRepositories(language: searchLanguage)
        } else {
            await self.loadRepositories()
        }
    }
}
