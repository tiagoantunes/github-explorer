//
//  RepositoriesViewController+Search.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

// MARK: - UISearchResultsUpdating

extension RepositoriesViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        // Cancel previous search
        self.searchWorkItem?.cancel()

        guard let searchText = searchController.searchBar.text else { return }

        Logger.debug("Search text changed: '\(searchText)' (debouncing 500ms)", log: Logger.ui)

        // Debounce search by 500ms
        let workItem = DispatchWorkItem { [weak self] in
            Logger.debug("Executing debounced search for: '\(searchText)'", log: Logger.ui)
            Task {
                await self?.viewModel.searchRepositories(language: searchText)
                await MainActor.run {
                    self?.updateUI()
                }
            }
        }

        self.searchWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
    }
}
