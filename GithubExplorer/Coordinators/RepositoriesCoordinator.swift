//
//  RepositoriesCoordinator.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit
import SwiftUI

/// Coordinator for the repositories list and detail screens
final class RepositoriesCoordinator: NSObject {
    private let navigationController: UINavigationController

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        super.init()
        self.navigationController.delegate = self
    }

    func start() {
        let apiClient = GithubAPIClient()
        let repository = RepositoryRepository(apiClient: apiClient)
        let viewModel = RepositoriesViewModel(repository: repository)
        let viewController = RepositoriesViewController(viewModel: viewModel)
        viewController.delegate = self

        self.navigationController.pushViewController(viewController, animated: false)
    }

    func showDetail(for repository: Repository) {
        let viewModel = RepositoryDetailViewModel(repository: repository)
        let detailView = RepositoryDetailView(viewModel: viewModel)
        let hostingController = UIHostingController(rootView: detailView)
        self.navigationController.pushViewController(hostingController, animated: true)
    }
}

// MARK: - RepositoriesViewControllerDelegate

extension RepositoriesCoordinator: RepositoriesViewControllerDelegate {
    func repositoriesViewController(_ viewController: RepositoriesViewController, didSelectRepository repository: Repository) {
        self.showDetail(for: repository)
    }
}

// MARK: - UINavigationControllerDelegate

extension RepositoriesCoordinator: UINavigationControllerDelegate {
    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation: UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {
        // Use custom transition when pushing to detail or popping back
        switch operation {
        case .push:
            return RepositoryTransitionAnimator(isPresenting: true)
        case .pop:
            return RepositoryTransitionAnimator(isPresenting: false)
        default:
            return nil
        }
    }
}
