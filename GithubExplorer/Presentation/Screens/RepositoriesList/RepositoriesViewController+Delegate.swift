//
//  RepositoriesViewController+Delegate.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

// MARK: - UICollectionViewDelegate

extension RepositoriesViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let repository = self.viewModel.repositories[indexPath.item]
        Logger.info("User selected repository: \(repository.fullName)", log: Logger.ui)
        let cell = collectionView.cellForItem(at: indexPath) as? RepositoryCell
        self.delegate?.repositoriesViewController(self, didSelectRepository: repository, fromCell: cell)
    }

    // MARK: - Pull-to-refresh handling

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        guard let refreshControl = self.collectionView.refreshControl else { return }

        // Check if refresh control is refreshing (user pulled past threshold)
        if refreshControl.isRefreshing && !self.isManuallyRefreshing {
            // Now that finger is released, perform the actual refresh
            self.performActualRefresh()
        }
    }

    // MARK: - Pagination handling

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Calculate if we're near the bottom
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let scrollViewHeight = scrollView.frame.size.height

        // Trigger load more when user is 200 points from bottom
        let threshold: CGFloat = 200
        if offsetY > contentHeight - scrollViewHeight - threshold {
            // Check if we should load more (ViewModel decides based on all state)
            if self.viewModel.shouldLoadMore {
                Logger.debug("Pagination threshold reached, triggering load more", log: Logger.ui)
                Task {
                    await self.viewModel.loadMoreRepositories()
                    await MainActor.run {
                        self.updateUI()
                        self.collectionView.reloadData() // Refresh footer state
                    }
                }
            }
        }
    }
}
