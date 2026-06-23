//
//  Localization.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Centralized localization helper for accessing localized strings
enum L10n {

    // MARK: - Repositories List

    enum Repositories {
        static let title = NSLocalizedString("repositories.title", comment: "Main screen title")
        static let searchPlaceholder = NSLocalizedString("repositories.search.placeholder", comment: "Search bar placeholder")

        enum Empty {
            static let title = NSLocalizedString("repositories.empty.title", comment: "Empty state title")
            static let message = NSLocalizedString("repositories.empty.message", comment: "Empty state message")
        }

        enum Error {
            static let title = NSLocalizedString("repositories.error.title", comment: "Error state title")
            static let retry = NSLocalizedString("repositories.error.retry", comment: "Retry button")
        }

        enum Sort {
            static let title = NSLocalizedString("repositories.sort.title", comment: "Sort dialog title")
            static let message = NSLocalizedString("repositories.sort.message", comment: "Sort dialog message")
            static let stars = NSLocalizedString("repositories.sort.stars", comment: "Sort by stars")
            static let forks = NSLocalizedString("repositories.sort.forks", comment: "Sort by forks")
            static let updated = NSLocalizedString("repositories.sort.updated", comment: "Sort by last updated")
        }
    }

    // MARK: - Repository Detail

    enum Detail {
        enum Description {
            static let title = NSLocalizedString("detail.description.title", comment: "Description section title")
        }

        enum Statistics {
            static let title = NSLocalizedString("detail.statistics.title", comment: "Statistics section title")
            static let stars = NSLocalizedString("detail.statistics.stars", comment: "Stars label")
            static let forks = NSLocalizedString("detail.statistics.forks", comment: "Forks label")
        }

        enum Details {
            static let title = NSLocalizedString("detail.details.title", comment: "Details section title")
            static let language = NSLocalizedString("detail.details.language", comment: "Language label")
            static let lastUpdated = NSLocalizedString("detail.details.lastUpdated", comment: "Last updated label")
        }

        enum GitHub {
            static let title = NSLocalizedString("detail.github.title", comment: "View on GitHub")
        }
    }

    // MARK: - Common

    enum Common {
        static let loading = NSLocalizedString("common.loading", comment: "Loading indicator")
        static let error = NSLocalizedString("common.error", comment: "Error title")
        static let ok = NSLocalizedString("common.ok", comment: "OK button")
        static let cancel = NSLocalizedString("common.cancel", comment: "Cancel button")
    }

    // MARK: - Network Errors

    enum NetworkError {
        static let network = NSLocalizedString("error.network", comment: "Network error message")
        static let rateLimit = NSLocalizedString("error.rateLimit", comment: "Rate limit error message")
        static let invalidResponse = NSLocalizedString("error.invalidResponse", comment: "Invalid response error")
        static let decoding = NSLocalizedString("error.decoding", comment: "Decoding error message")
        static let unknown = NSLocalizedString("error.unknown", comment: "Unknown error message")
    }
}
