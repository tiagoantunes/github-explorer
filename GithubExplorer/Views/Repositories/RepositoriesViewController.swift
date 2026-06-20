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
        searchController.searchBar.placeholder = "Search by language (e.g., Swift, Rust)"
        return searchController
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    // Empty state components
    private let emptyImageView = UIImageView()
    private let emptyTitleLabel = UILabel()
    private let emptyMessageLabel = UILabel()

    private lazy var emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.alignment = .center

        emptyImageView.tintColor = .systemGray3
        emptyImageView.contentMode = .scaleAspectFit
        emptyImageView.translatesAutoresizingMaskIntoConstraints = false

        emptyTitleLabel.font = .preferredFont(forTextStyle: .title2)
        emptyTitleLabel.textColor = .label
        emptyTitleLabel.textAlignment = .center

        emptyMessageLabel.font = .preferredFont(forTextStyle: .subheadline)
        emptyMessageLabel.textColor = .secondaryLabel
        emptyMessageLabel.textAlignment = .center
        emptyMessageLabel.numberOfLines = 0

        stackView.addArrangedSubview(emptyImageView)
        stackView.addArrangedSubview(emptyTitleLabel)
        stackView.addArrangedSubview(emptyMessageLabel)

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),

            emptyMessageLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 300),

            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])

        view.isHidden = true
        return view
    }()

    // Error state components
    private let errorImageView = UIImageView()
    private let errorTitleLabel = UILabel()
    private let errorMessageLabel = UILabel()
    private let errorRetryButton = UIButton(type: .system)

    private lazy var errorStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center

        errorImageView.tintColor = .systemOrange
        errorImageView.contentMode = .scaleAspectFit
        errorImageView.translatesAutoresizingMaskIntoConstraints = false

        errorTitleLabel.font = .preferredFont(forTextStyle: .title2)
        errorTitleLabel.textColor = .label
        errorTitleLabel.textAlignment = .center

        errorMessageLabel.font = .preferredFont(forTextStyle: .subheadline)
        errorMessageLabel.textColor = .secondaryLabel
        errorMessageLabel.textAlignment = .center
        errorMessageLabel.numberOfLines = 0

        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.title = "Try Again"
        buttonConfig.baseBackgroundColor = .systemBlue
        buttonConfig.baseForegroundColor = .white
        buttonConfig.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24)
        buttonConfig.cornerStyle = .medium
        errorRetryButton.configuration = buttonConfig
        errorRetryButton.addTarget(self, action: #selector(handleRetry), for: .touchUpInside)

        stackView.addArrangedSubview(errorImageView)
        stackView.addArrangedSubview(errorTitleLabel)
        stackView.addArrangedSubview(errorMessageLabel)
        stackView.setCustomSpacing(24, after: errorMessageLabel)
        stackView.addArrangedSubview(errorRetryButton)

        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            errorImageView.widthAnchor.constraint(equalToConstant: 80),
            errorImageView.heightAnchor.constraint(equalToConstant: 80),

            errorMessageLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 300),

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

        // Add footer for loading/error states during pagination
        let footerSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(80)
        )
        let footer = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: footerSize,
            elementKind: UICollectionView.elementKindSectionFooter,
            alignment: .bottom
        )
        section.boundarySupplementaryItems = [footer]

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
        switch self.viewModel.viewState {
        case .loading:
            self.showLoadingState()

        case .content(let repositories):
            self.showContentState(repositories: repositories)

        case .empty(let state):
            self.showEmptyState(state)

        case .error(let state):
            self.showErrorState(state)
        }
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

        self.emptyImageView.image = UIImage(systemName: state.iconName)
        self.emptyTitleLabel.text = state.title
        self.emptyMessageLabel.text = state.message
    }

    private func showErrorState(_ state: ViewState<[Repository]>.ErrorState) {
        self.activityIndicator.stopAnimating()
        self.collectionView.isHidden = true
        self.emptyStateView.isHidden = true
        self.errorStateView.isHidden = false

        self.errorImageView.image = UIImage(systemName: state.iconName)
        self.errorTitleLabel.text = state.title
        self.errorMessageLabel.text = state.message
        self.errorRetryButton.isHidden = !state.canRetry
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

    private func handleLoadMoreRetry() {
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
            title: "Sort Repositories",
            message: "Choose how to sort the list",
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
            // Check if we should load more (ViewModel decides based on all state)
            if self.viewModel.shouldLoadMore {
                Logger.debug("Pagination threshold reached, triggering load more", log: Logger.ui)
                Task {
                    await self.viewModel.loadMoreRepositories()
                    await MainActor.run {
                        self.updateUI()
                        self.collectionView.reloadData() // Refresh footer state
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
