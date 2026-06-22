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
final class RepositoriesViewController: UIViewController, RepositoriesViewControllerProtocol {

    // MARK: - Properties

    let viewModel: RepositoriesViewModel // internal for extensions
    weak var delegate: RepositoriesViewControllerDelegate?

    lazy var collectionView: UICollectionView = { // internal for extensions
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: RepositoriesCollectionViewLayout.createTwoColumnLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(RepositoryCell.self, forCellWithReuseIdentifier: RepositoryCell.reuseIdentifier)
        collectionView.register(
            LoadingFooterView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: LoadingFooterView.reuseIdentifier
        )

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
        searchController.searchBar.placeholder = L10n.Repositories.searchPlaceholder
        return searchController
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // State views
    private lazy var emptyStateView: EmptyStateView = {
        let view = EmptyStateView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()

    private lazy var errorStateView: ErrorStateView = {
        let view = ErrorStateView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        view.onRetry = { [weak self] in
            self?.handleRetry()
        }
        return view
    }()

    var searchWorkItem: DispatchWorkItem? // internal for extensions
    var isManuallyRefreshing = false // internal for extensions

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
        self.title = L10n.Repositories.title
        self.view.backgroundColor = .systemBackground

        // Keep large title display mode
        self.navigationItem.largeTitleDisplayMode = .always

        self.navigationItem.searchController = self.searchController
        self.navigationItem.hidesSearchBarWhenScrolling = false
        self.definesPresentationContext = true

        // Add sort button to right bar button item
        let sortButton = UIBarButtonItem(
            title: self.viewModel.currentSortOption.displayName,
            style: .plain,
            target: self,
            action: #selector(handleSortButtonTap)
        )
        self.navigationItem.rightBarButtonItem = sortButton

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

    func performActualRefresh() { // internal for extensions
        guard !self.isManuallyRefreshing else { return }
        self.isManuallyRefreshing = true

        Logger.info("User initiated pull-to-refresh", log: Logger.ui)

        Task {
            // Perform the refresh operation
            if let searchText = self.searchController.searchBar.text, !searchText.isEmpty {
                Logger.debug("Refreshing search results for '\(searchText)'", log: Logger.ui)
                await self.viewModel.searchRepositories(language: searchText)
            } else {
                Logger.debug("Refreshing popular repositories (force refresh, bypass cache)", log: Logger.ui)
                await self.viewModel.loadRepositories(forceRefresh: true)
            }

            // End refreshing after async operation completes
            await MainActor.run {
                self.collectionView.refreshControl?.endRefreshing()
                self.isManuallyRefreshing = false
                self.updateUI()
            }
        }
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

    func updateUI() { // internal for extensions
        switch self.viewModel.viewState {
        case .loading:
            self.showLoadingState()

        case .content(let repositories, let pagination):
            self.showContentState(repositories: repositories)
            self.handlePaginationState(pagination)

        case .contentWithRefreshError(let repositories, let errorMessage, let pagination):
            self.showContentState(repositories: repositories)
            self.showErrorAlert(errorMessage)
            self.handlePaginationState(pagination)

        case .empty(let state):
            self.showEmptyState(state)

        case .error(let state):
            self.showErrorState(state)
        }
    }

    private func handlePaginationState(_ state: PaginationState) {
        // Footer visibility and state will be managed by collection view
        // The footer will query pagination state when needed
        self.collectionView.reloadData() // Refresh footer if visible
    }

    private func showLoadingState() {
        self.activityIndicator.startAnimating()
        self.collectionView.isHidden = true
        self.emptyStateView.isHidden = true
        self.errorStateView.isHidden = true
    }

    private func showContentState(repositories: [Repository]) {
        self.activityIndicator.stopAnimating()
        self.collectionView.isHidden = false
        self.emptyStateView.isHidden = true
        self.errorStateView.isHidden = true
        self.collectionView.reloadData()

        // If there's an error but we have repositories (pagination failed), show alert
        if let errorMessage = self.viewModel.errorMessage {
            self.showErrorAlert(errorMessage)
        }
    }

    private func showEmptyState(_ state: ViewState<[Repository]>.EmptyState) {
        self.activityIndicator.stopAnimating()
        self.collectionView.isHidden = true
        self.emptyStateView.isHidden = false
        self.errorStateView.isHidden = true

        self.emptyStateView.configure(title: state.title, message: state.message, iconName: state.iconName)
    }

    private func showErrorState(_ state: ViewState<[Repository]>.ErrorState) {
        self.activityIndicator.stopAnimating()
        self.collectionView.isHidden = true
        self.emptyStateView.isHidden = true
        self.errorStateView.isHidden = false

        self.errorStateView.configure(title: state.title, message: state.message, iconName: state.iconName)
    }

    private func showErrorAlert(_ message: String) {
        let alert = UIAlertController(
            title: L10n.Common.error,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: L10n.Common.ok, style: .default) { [weak self] _ in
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

    func handleLoadMoreRetry() { // internal for extensions
        Logger.info("User tapped retry on pagination footer", log: Logger.ui)

        Task {
            await self.viewModel.retryLoadMore()
            await MainActor.run {
                self.collectionView.reloadData() // Refresh footer
            }
        }
    }

    @objc private func handleSortButtonTap() {
        Logger.info("User tapped sort button", log: Logger.ui)
        self.showSortOptions()
    }

    private func updateSortButtonTitle() {
        self.navigationItem.rightBarButtonItem?.title = self.viewModel.currentSortOption.displayName
    }

    private func scrollToTop() {
        guard !self.viewModel.repositories.isEmpty else { return }
        self.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: true)
    }

    private func showSortOptions() {
        let alertController = UIAlertController(
            title: L10n.Repositories.Sort.title,
            message: L10n.Repositories.Sort.message,
            preferredStyle: .actionSheet
        )

        // Add action for each sort option
        for sortOption in SortOption.allCases {
            let action = UIAlertAction(
                title: sortOption.displayName,
                style: .default
            ) { [weak self] _ in
                self?.handleSortSelection(sortOption)
            }

            // Add checkmark if currently selected
            if sortOption == self.viewModel.currentSortOption {
                action.setValue(true, forKey: "checked")
            }

            alertController.addAction(action)
        }

        // Present (no cancel button - user can tap outside to dismiss)
        self.present(alertController, animated: true)
    }

    private func handleSortSelection(_ sortOption: SortOption) {
        Logger.info("User selected sort option: \(sortOption.displayName)", log: Logger.ui)

        Task { @MainActor in
            // Start the sort operation
            await self.viewModel.changeSortOption(sortOption)

            // Update UI after sort completes
            self.updateUI()
            self.updateSortButtonTitle()
            self.scrollToTop()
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

// Protocol conformances are in separate files:
// - RepositoriesViewController+DataSource.swift
// - RepositoriesViewController+Delegate.swift
// - RepositoriesViewController+Search.swift
