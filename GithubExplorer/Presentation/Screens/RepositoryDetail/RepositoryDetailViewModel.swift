//
//  RepositoryDetailViewModel.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

// MARK: - Detail View State

/// View state for repository detail screen
enum DetailViewState {
    case loading
    case content(DetailContent)
    case error(DetailErrorState)

    struct DetailContent {
        let repository: Repository
        let formattedStars: String
        let formattedForks: String
        let formattedDate: String
        let languageDisplay: String

        // UI Strings
        let descriptionTitle: String
        let statisticsTitle: String
        let starsTitle: String
        let forksTitle: String
        let detailsTitle: String
        let languageTitle: String
        let lastUpdatedTitle: String
        let viewOnGithubTitle: String
    }

    struct DetailErrorState {
        let title: String
        let message: String
        let iconName: String
    }
}

/// Protocol for detail ViewModels
protocol DetailViewStateProvider {
    var viewState: DetailViewState { get }
}

// MARK: - ViewModel

/// Observable object to control avatar visibility during transitions
@Observable
final class AvatarVisibility {
    var isVisible = true
}

/// ViewModel for the repository detail screen
@Observable
final class RepositoryDetailViewModel: DetailViewStateProvider {
    let repository: Repository
    let avatarVisibility: AvatarVisibility

    var viewState: DetailViewState {
        return .content(DetailViewState.DetailContent(
            repository: self.repository,
            formattedStars: self.formatNumber(self.repository.stargazersCount),
            formattedForks: self.formatNumber(self.repository.forksCount),
            formattedDate: self.formatDate(self.repository.updatedAt),
            languageDisplay: self.repository.language ?? "Unknown",
            descriptionTitle: L10n.Detail.Description.title,
            statisticsTitle: L10n.Detail.Statistics.title,
            starsTitle: L10n.Detail.Statistics.stars,
            forksTitle: L10n.Detail.Statistics.forks,
            detailsTitle: L10n.Detail.Details.title,
            languageTitle: L10n.Detail.Details.language,
            lastUpdatedTitle: L10n.Detail.Details.lastUpdated,
            viewOnGithubTitle: L10n.Detail.GitHub.title
        ))
    }

    init(repository: Repository, avatarVisibility: AvatarVisibility = AvatarVisibility()) {
        self.repository = repository
        self.avatarVisibility = avatarVisibility
    }

    // MARK: - Helpers

    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    private func formatDate(_ dateString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        guard let date = isoFormatter.date(from: dateString) else {
            return dateString
        }

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
