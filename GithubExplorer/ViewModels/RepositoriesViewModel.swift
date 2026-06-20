//
//  RepositoriesViewModel.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// ViewModel for the repositories list screen using @Observable macro (iOS 17+)
@Observable
final class RepositoriesViewModel {
    var repositories: [Repository] = []
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?

    private let repository: RepositoryRepositoryProtocol
    private var currentPage = 1
    private var currentSearchLanguage: String?
    private(set) var canLoadMore = true

    init(repository: RepositoryRepositoryProtocol) {
        self.repository = repository
    }

    /// Loads public repositories from Github
    @MainActor
    func loadRepositories() async {
        self.isLoading = true
        self.errorMessage = nil
        self.currentPage = 1
        self.currentSearchLanguage = "" // Empty string means load popular repos
        self.canLoadMore = true

        defer { self.isLoading = false }

        do {
            self.repositories = try await self.repository.searchRepositories(language: "stars:>1000", page: 1)
            self.canLoadMore = self.repositories.count >= 30
        } catch let error as NetworkError {
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        } catch {
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        }
    }

    /// Searches repositories by programming language
    /// - Parameter language: The programming language to filter by
    @MainActor
    func searchRepositories(language: String) async {
        guard !language.isEmpty else {
            await self.loadRepositories()
            return
        }

        self.isLoading = true
        self.errorMessage = nil
        self.currentPage = 1
        self.currentSearchLanguage = language
        self.canLoadMore = true

        defer { self.isLoading = false }

        do {
            self.repositories = try await self.repository.searchRepositories(language: language, page: 1)
            // Github API returns max 1000 results (100 pages * 10 items), but we limit to reasonable amount
            self.canLoadMore = self.repositories.count >= 30
        } catch let error as NetworkError {
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        } catch {
            self.errorMessage = error.localizedDescription
            self.canLoadMore = false
        }
    }

    /// Loads more repositories (next page)
    @MainActor
    func loadMoreRepositories() async {
        guard !self.isLoadingMore, !self.isLoading, self.canLoadMore else { return }

        self.isLoadingMore = true
        defer { self.isLoadingMore = false }

        self.currentPage += 1

        do {
            let newRepositories: [Repository]
            if let searchLanguage = self.currentSearchLanguage, !searchLanguage.isEmpty {
                // Searching by language
                newRepositories = try await self.repository.searchRepositories(language: searchLanguage, page: self.currentPage)
            } else {
                // Loading popular repos (initial screen)
                newRepositories = try await self.repository.searchRepositories(language: "stars:>1000", page: self.currentPage)
            }

            // If we got fewer than expected, we've reached the end
            if newRepositories.count < 30 {
                self.canLoadMore = false
            }

            // Avoid duplicates
            let newUniqueRepositories = newRepositories.filter { newRepo in
                !self.repositories.contains(where: { $0.id == newRepo.id })
            }

            self.repositories.append(contentsOf: newUniqueRepositories)

        } catch let error as NetworkError {
            // Don't show error for pagination failures, just stop loading more
            self.canLoadMore = false
            print("Failed to load more: \(error.localizedDescription)")
        } catch {
            self.canLoadMore = false
            print("Failed to load more: \(error.localizedDescription)")
        }
    }

    /// Clears any error messages
    func clearError() {
        self.errorMessage = nil
    }
}
