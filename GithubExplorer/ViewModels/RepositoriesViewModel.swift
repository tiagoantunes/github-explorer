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
enum PaginationState: Equatable {
    case idle
    case loading
    case error(message: String)
    case reachedEnd
}

enum ViewState<Content> {
    case loading
    case content(Content, pagination: PaginationState)
    case contentWithRefreshError(Content, errorMessage: String, pagination: PaginationState)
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
    var errorMessage: String?

    private let repository: RepositoryRepositoryProtocol
    private var currentPage = 1
    private var currentSearchLanguage: String?
    private(set) var canLoadMore = true
    private(set) var currentSortOption: SortOption = .stars
    private var isLoadingMore = false
    private var paginationErrorMessage: String?

    /// Computed pagination state based on loading and error flags
    private var paginationState: PaginationState {
        if isLoadingMore {
            return .loading
        } else if let errorMessage = paginationErrorMessage {
            return .error(message: errorMessage)
        } else if !canLoadMore {
            return .reachedEnd
        } else {
            return .idle
        }
    }

    /// Whether we should trigger automatic load more
    var shouldLoadMore: Bool {
        return self.canLoadMore && !self.isLoadingMore && !self.isLoading && self.paginationErrorMessage == nil
    }

    // MARK: - View State

    /// Computed property that determines the current view state
    var viewState: ViewState<[Repository]> {
        if isLoading && repositories.isEmpty {
            return .loading
        }

        if let errorMessage = errorMessage, repositories.isEmpty {
            return .error(ViewState.ErrorState(
                title: L10n.Repositories.Error.title,
                message: errorMessage,
                iconName: "exclamationmark.triangle.fill",
                canRetry: true
            ))
        }

        if repositories.isEmpty {
            return .empty(ViewState.EmptyState(
                title: L10n.Repositories.Empty.title,
                message: L10n.Repositories.Empty.message,
                iconName: "magnifyingglass"
            ))
        }

        // If we have repositories AND an error message, it means force refresh failed
        // Show content with an alert about the refresh failure
        if let errorMessage = errorMessage {
            return .contentWithRefreshError(repositories, errorMessage: errorMessage, pagination: paginationState)
        }

        return .content(repositories, pagination: paginationState)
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

            if self.repositories.isEmpty {
                self.repositories = []
            }

            self.errorMessage = error.localizedDescription
        } catch {
            Logger.error("Failed to load repositories", error: error, log: Logger.viewModel)

            if self.repositories.isEmpty {
                self.repositories = []
            }

            self.errorMessage = error.localizedDescription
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
            self.repositories = []
            self.errorMessage = error.localizedDescription
        } catch {
            Logger.error("Search failed for language '\(language)'", error: error, log: Logger.viewModel)
            self.repositories = []
            self.errorMessage = error.localizedDescription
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
            self.paginationErrorMessage = error.localizedDescription
            self.currentPage -= 1 // Rollback page increment so retry works
        } catch {
            Logger.error("Pagination failed on page \(self.currentPage)", error: error, log: Logger.viewModel)
            self.paginationErrorMessage = error.localizedDescription
            self.currentPage -= 1 // Rollback page increment so retry works
        }
    }

    /// Clears any error messages
    func clearError() {
        self.errorMessage = nil
    }

    /// Clears pagination error
    func clearPaginationError() {
        self.paginationErrorMessage = nil
    }

    /// Retries loading more repositories after a pagination error
    @MainActor
    func retryLoadMore() async {
        Logger.info("Retrying pagination after error", log: Logger.viewModel)
        self.paginationErrorMessage = nil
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
