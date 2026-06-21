//
//  RepositoriesViewControllerProtocol.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Protocol defining the interface for RepositoriesViewController
/// Used by extensions to access necessary properties and methods
protocol RepositoriesViewControllerProtocol: AnyObject {

    // MARK: - Properties

    var viewModel: RepositoriesViewModel { get }
    var collectionView: UICollectionView { get }
    var searchWorkItem: DispatchWorkItem? { get set }
    var isManuallyRefreshing: Bool { get set }

    // MARK: - Methods

    func updateUI()
    func performActualRefresh()
    func handleLoadMoreRetry()
}
