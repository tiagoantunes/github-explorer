//
//  Coordinator.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Base protocol for all coordinators in the app
/// Coordinators manage navigation flow and screen transitions
protocol Coordinator: AnyObject {
    /// Starts the coordinator's flow
    func start()
}

/// Protocol for coordinators that manage a navigation controller
protocol NavigationCoordinator: Coordinator {
    /// The navigation controller managed by this coordinator
    var navigationController: UINavigationController { get }
}
