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
final class RepositoriesCoordinator {
    private let navigationController: UINavigationController

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        // Placeholder for now - will be implemented with actual ViewController
        let viewController = UIViewController()
        viewController.view.backgroundColor = .systemBackground
        viewController.title = "Github Repositories"

        let label = UILabel()
        label.text = "Loading repositories..."
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        viewController.view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: viewController.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: viewController.view.centerYAnchor)
        ])

        navigationController.pushViewController(viewController, animated: false)
    }

    func showDetail(for repository: Repository) {
        // Will be implemented with SwiftUI detail view
    }
}
