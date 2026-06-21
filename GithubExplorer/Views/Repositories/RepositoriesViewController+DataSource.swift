//
//  RepositoriesViewController+DataSource.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

// MARK: - UICollectionViewDataSource

extension RepositoriesViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.repositories.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: RepositoryCell.reuseIdentifier,
            for: indexPath
        ) as? RepositoryCell else {
            return UICollectionViewCell()
        }

        let repository = self.viewModel.repositories[indexPath.item]
        cell.configure(with: repository)

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionFooter else {
            return UICollectionReusableView()
        }

        guard let footer = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: LoadingFooterView.reuseIdentifier,
            for: indexPath
        ) as? LoadingFooterView else {
            return UICollectionReusableView()
        }

        // Configure footer based on ViewModel state only (proper encapsulation)
        if self.viewModel.showPaginationFooter {
            footer.configure(isLoading: self.viewModel.isLoadingMore, error: self.viewModel.paginationError)
            footer.onRetry = { [weak self] in
                self?.handleLoadMoreRetry()
            }
        } else {
            footer.configure(isLoading: false, error: nil)
        }

        return footer
    }
}
