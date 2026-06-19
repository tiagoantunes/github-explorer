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
    var errorMessage: String?

    private let repository: RepositoryRepositoryProtocol

    init(repository: RepositoryRepositoryProtocol) {
        self.repository = repository
    }

    /// Loads public repositories from Github
    @MainActor
    func loadRepositories() async {
        self.isLoading = true
        self.errorMessage = nil

        defer { self.isLoading = false }

        do {
            self.repositories = try await self.repository.fetchRepositories()
        } catch let error as NetworkError {
            self.errorMessage = error.localizedDescription
        } catch {
            self.errorMessage = error.localizedDescription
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

        defer { self.isLoading = false }

        do {
            self.repositories = try await self.repository.searchRepositories(language: language)
        } catch let error as NetworkError {
            self.errorMessage = error.localizedDescription
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    /// Clears any error messages
    func clearError() {
        self.errorMessage = nil
    }
}
