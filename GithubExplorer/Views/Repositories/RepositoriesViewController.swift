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
    func repositoriesViewController(_ viewController: RepositoriesViewController, didSelectRepository repository: Repository, fromCell cell: RepositoryCell?)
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

        // Configure for proper pull-to-refresh behavior
        collectionView.alwaysBounceVertical = true
        collectionView.contentInsetAdjustmentBehavior = .automatic

        // Disable scrollsToTop temporarily while refreshing to prevent conflicts
        collectionView.scrollsToTop = true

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

    private lazy var emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center

        let imageView = UIImageView(image: UIImage(systemName: "tray"))
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = "No repositories found"
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .systemGray
        label.textAlignment = .center

        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(label)

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 60),
            imageView.heightAnchor.constraint(equalToConstant: 60),

            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        view.isHidden = true
        return view
    }()

    private lazy var errorStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center

        let imageView = UIImageView(image: UIImage(systemName: "exclamationmark.triangle"))
        imageView.tintColor = .systemRed
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Something went wrong"
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.font = .preferredFont(forTextStyle: .subheadline)
        messageLabel.textColor = .systemGray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.tag = 100 // Tag to update message later

        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Retry", for: .normal)
        retryButton.addTarget(self, action: #selector(handleRetry), for: .touchUpInside)

        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(messageLabel)
        stackView.addArrangedSubview(retryButton)

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 60),
            imageView.heightAnchor.constraint(equalToConstant: 60),

            messageLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 300),

            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])

        view.isHidden = true
        return view
    }()

    private var searchWorkItem: DispatchWorkItem?
    private var isManuallyRefreshing = false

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

        self.view.addSubview(self.collectionView)
        self.view.addSubview(self.emptyStateView)
        self.view.addSubview(self.errorStateView)
        self.view.addSubview(self.activityIndicator)

        // Setup pull-to-refresh
        self.setupRefreshControl()

        NSLayoutConstraint.activate([
            self.collectionView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.collectionView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.collectionView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.collectionView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

            self.emptyStateView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.emptyStateView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.emptyStateView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.emptyStateView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

            self.errorStateView.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.errorStateView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.errorStateView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.errorStateView.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),

            self.activityIndicator.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            self.activityIndicator.centerYAnchor.constraint(equalTo: self.view.centerYAnchor)
        ])
    }

    private func setupRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = .label // Matches the app's text color for better integration
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        self.collectionView.refreshControl = refreshControl
    }

    @objc private func handleRefresh() {
        // This is called by UIRefreshControl when it enters refreshing state
        // But we don't want to start the request yet - wait for finger release
        // We'll trigger the actual refresh in scrollViewDidEndDragging
    }

    private func performActualRefresh() {
        guard !self.isManuallyRefreshing else { return }
        self.isManuallyRefreshing = true

        Logger.info("User initiated pull-to-refresh", log: Logger.ui)

        Task {
            // Perform the refresh operation
            if let searchText = self.searchController.searchBar.text, !searchText.isEmpty {
                Logger.debug("Refreshing search results for '\(searchText)'", log: Logger.ui)
                await self.viewModel.searchRepositories(language: searchText)
            } else {
                Logger.debug("Refreshing popular repositories", log: Logger.ui)
                await self.viewModel.loadRepositories()
            }

            // End refreshing after async operation completes
            await MainActor.run {
                self.collectionView.refreshControl?.endRefreshing()
                self.isManuallyRefreshing = false
                self.updateUI()
            }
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
        Logger.info("Loading initial repository data", log: Logger.ui)
        Task {
            await self.viewModel.loadRepositories()
            self.updateUI()
        }
    }

    // MARK: - UI Updates

    private func updateUI() {
        let hasRepositories = !self.viewModel.repositories.isEmpty
        let hasError = self.viewModel.errorMessage != nil
        let isLoading = self.viewModel.isLoading

        // Show/hide appropriate views based on state
        if isLoading && !hasRepositories {
            // Initial loading - show spinner
            self.activityIndicator.startAnimating()
            self.collectionView.isHidden = true
            self.emptyStateView.isHidden = true
            self.errorStateView.isHidden = true
        } else if hasError && !hasRepositories {
            // Error state - show error view
            self.activityIndicator.stopAnimating()
            self.collectionView.isHidden = true
            self.emptyStateView.isHidden = true
            self.errorStateView.isHidden = false

            // Update error message
            if let messageLabel = self.errorStateView.viewWithTag(100) as? UILabel {
                messageLabel.text = self.viewModel.errorMessage
            }
        } else if !hasRepositories && !isLoading {
            // Empty state - show empty view
            self.activityIndicator.stopAnimating()
            self.collectionView.isHidden = true
            self.emptyStateView.isHidden = false
            self.errorStateView.isHidden = true
        } else {
            // Has repositories - show collection view
            self.activityIndicator.stopAnimating()
            self.collectionView.isHidden = false
            self.emptyStateView.isHidden = true
            self.errorStateView.isHidden = true
            self.collectionView.reloadData()

            // If there's an error but we have repositories (e.g., refresh failed)
            // Show an alert instead of full error screen
            if hasError, let errorMessage = self.viewModel.errorMessage {
                self.showErrorAlert(errorMessage)
            }
        }
    }

    private func showErrorAlert(_ message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.viewModel.clearError()
        })

        // Only present if not already presenting
        if self.presentedViewController == nil {
            self.present(alert, animated: true)
        }
    }

    @objc private func handleRetry() {
        Logger.info("User tapped retry button", log: Logger.ui)
        self.viewModel.clearError()

        Task {
            await self.viewModel.retry()
            self.updateUI()
        }
    }

    // MARK: - Helper Methods for Transition

    /// Finds the index of a repository in the current list
    /// - Parameter repository: The repository to find
    /// - Returns: The index if found, nil otherwise
    func findIndex(of repository: Repository) -> Int? {
        return self.viewModel.repositories.firstIndex(where: { $0.id == repository.id })
    }

    /// Returns the cell at the specified index if it's currently visible
    /// - Parameter index: The index of the cell
    /// - Returns: The cell if visible, nil otherwise
    func cell(at index: Int) -> RepositoryCell? {
        let indexPath = IndexPath(item: index, section: 0)
        return self.collectionView.cellForItem(at: indexPath) as? RepositoryCell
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
            // Check if we should load more
            if self.viewModel.canLoadMore && !self.viewModel.isLoadingMore && !self.viewModel.isLoading {
                Logger.debug("Pagination threshold reached, triggering load more", log: Logger.ui)
                Task {
                    await self.viewModel.loadMoreRepositories()
                    await MainActor.run {
                        self.updateUI()
                    }
                }
            }
        }
    }
}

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
