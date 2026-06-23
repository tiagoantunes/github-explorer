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
final class RepositoriesCoordinator: NSObject, NavigationCoordinator {
    let navigationController: UINavigationController
    private let dependencyContainer: DependencyContainer
    private var selectedCell: RepositoryCell?

    init(navigationController: UINavigationController, dependencyContainer: DependencyContainer) {
        self.navigationController = navigationController
        self.dependencyContainer = dependencyContainer
        super.init()
        self.navigationController.delegate = self
    }

    // MARK: - Coordinator

    func start() {
        let viewModel = self.dependencyContainer.makeRepositoriesViewModel()
        let viewController = RepositoriesViewController(viewModel: viewModel)
        viewController.delegate = self

        self.navigationController.pushViewController(viewController, animated: false)
    }

    private var currentRepository: Repository?
    private var currentDetailViewModel: RepositoryDetailViewModel?

    func showDetail(for repository: Repository, fromCell cell: RepositoryCell?) {
        self.selectedCell = cell
        self.currentRepository = repository
        let viewModel = self.dependencyContainer.makeRepositoryDetailViewModel(repository: repository)
        self.currentDetailViewModel = viewModel
        let detailView = RepositoryDetailView(viewModel: viewModel)
        let hostingController = UIHostingController(rootView: detailView)

        // Force inline navigation bar mode to prevent content jump after transition
        hostingController.navigationItem.largeTitleDisplayMode = .never

        self.navigationController.pushViewController(hostingController, animated: true)
    }
}

// MARK: - RepositoriesViewControllerDelegate

extension RepositoriesCoordinator: RepositoriesViewControllerDelegate {
    func repositoriesViewController(_ viewController: RepositoriesViewController, didSelectRepository repository: Repository, fromCell cell: RepositoryCell?) {
        self.showDetail(for: repository, fromCell: cell)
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
            let avatarVisibility = self.currentDetailViewModel?.avatarVisibility
            let animator = RepositoryTransitionAnimator(isPresenting: true, selectedCell: self.selectedCell, avatarVisibility: avatarVisibility)
            self.selectedCell = nil // Clear after use
            return animator
        case .pop:
            // Find the cell for the repository being dismissed
            var targetCell: RepositoryCell?
            if let repository = self.currentRepository,
               let listVC = toVC as? RepositoriesViewController {
                // Find the index of this repository
                if let index = listVC.findIndex(of: repository),
                   let cell = listVC.cell(at: index) {
                    targetCell = cell
                }
            }
            self.currentRepository = nil
            let avatarVisibility = self.currentDetailViewModel?.avatarVisibility
            self.currentDetailViewModel = nil
            return RepositoryTransitionAnimator(isPresenting: false, selectedCell: targetCell, avatarVisibility: avatarVisibility)
        default:
            return nil
        }
    }
}
