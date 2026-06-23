//
//  AppCoordinator.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Main app coordinator that manages the app's navigation flow
final class AppCoordinator: Coordinator {
    private let window: UIWindow
    private let dependencyContainer: DependencyContainer
    private var repositoriesCoordinator: RepositoriesCoordinator?

    init(window: UIWindow, dependencyContainer: DependencyContainer = DependencyContainer()) {
        self.window = window
        self.dependencyContainer = dependencyContainer
    }

    // MARK: - Coordinator

    func start() {
        let navigationController = UINavigationController()
        navigationController.navigationBar.prefersLargeTitles = true

        let repositoriesCoordinator = RepositoriesCoordinator(
            navigationController: navigationController,
            dependencyContainer: self.dependencyContainer
        )
        self.repositoriesCoordinator = repositoriesCoordinator

        window.rootViewController = navigationController
        repositoriesCoordinator.start()
    }
}
