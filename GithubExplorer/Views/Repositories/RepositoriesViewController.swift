//
//  RepositoriesViewController.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Protocol for repositories list navigation
protocol RepositoriesViewControllerDelegate: AnyObject {
    func repositoriesViewController(_ viewController: RepositoriesViewController, didSelectRepository repository: Repository)
}

/// Main view controller displaying the list of repositories using UICollectionView with compositional layout
final class RepositoriesViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: RepositoriesViewModel
    weak var delegate: RepositoriesViewControllerDelegate?

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: self.createLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(RepositoryCell.self, forCellWithReuseIdentifier: RepositoryCell.reuseIdentifier)
        return collectionView
    }()

    private lazy var searchController: UISearchController = {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search by language (e.g., Swift, Rust)"
        return searchController
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private var searchWorkItem: DispatchWorkItem?

    // MARK: - Initialization

    init(viewModel: RepositoriesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        self.setupUI()
        self.observeViewModel()
        self.loadInitialData()
    }

    // MARK: - Setup

    private func setupUI() {
        self.title = "Github Repositories"
        self.view.backgroundColor = .systemBackground

        // Keep large title display mode
        self.navigationItem.largeTitleDisplayMode = .always

        self.navigationItem.searchController = self.searchController
        self.navigationItem.hidesSearchBarWhenScrolling = false
        self.definesPresentationContext = true

        // Setup pull-to-refresh
        self.setupRefreshControl()

        self.view.addSubview(self.collectionView)
        self.view.addSubview(self.activityIndicator)

        NSLayoutConstraint.activate([
            self.collectionView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.collectionView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

            self.activityIndicator.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            self.activityIndicator.centerYAnchor.constraint(equalTo: self.view.centerYAnchor)
        ])
    }

    private func setupRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)

        // Configure for smooth progressive appearance
        refreshControl.tintColor = .systemBlue

        self.collectionView.refreshControl = refreshControl

        // Ensure collection view allows bouncing and alwaysBounceVertical
        self.collectionView.alwaysBounceVertical = true
    }

    @objc private func handleRefresh() {
        Task { @MainActor in
            // If search is active, refresh search results
            if let searchText = self.searchController.searchBar.text, !searchText.isEmpty {
                await self.viewModel.searchRepositories(language: searchText)
            } else {
                // Otherwise refresh all repositories
                await self.viewModel.loadRepositories()
            }

            // End refreshing after data is loaded
            self.collectionView.refreshControl?.endRefreshing()
            self.updateUI()
        }
    }

    private func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(0.5),
            heightDimension: .estimated(200)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(200)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])
        group.interItemSpacing = .fixed(8)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 8
        section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)

        return UICollectionViewCompositionalLayout(section: section)
    }

    private func observeViewModel() {
        // Using withObservationTracking for @Observable
        // This will be called whenever observed properties change
        self.updateUI()
    }

    private func loadInitialData() {
        Task {
            await self.viewModel.loadRepositories()
            self.updateUI()
        }
    }

    // MARK: - UI Updates

    private func updateUI() {
        if self.viewModel.isLoading {
            self.activityIndicator.startAnimating()
        } else {
            self.activityIndicator.stopAnimating()
        }

        self.collectionView.reloadData()

        if let errorMessage = self.viewModel.errorMessage {
            self.showError(errorMessage)
        }
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.clearError()
            Task {
                await self?.viewModel.loadRepositories()
                self?.updateUI()
            }
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            self?.viewModel.clearError()
        })

        self.present(alert, animated: true)
    }
}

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
}

// MARK: - UICollectionViewDelegate

extension RepositoriesViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let repository = self.viewModel.repositories[indexPath.item]
        self.delegate?.repositoriesViewController(self, didSelectRepository: repository)
    }
}

// MARK: - UISearchResultsUpdating

extension RepositoriesViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        // Cancel previous search
        self.searchWorkItem?.cancel()

        guard let searchText = searchController.searchBar.text else { return }

        // Debounce search by 500ms
        let workItem = DispatchWorkItem { [weak self] in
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
