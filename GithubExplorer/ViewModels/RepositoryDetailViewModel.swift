//
//  RepositoryDetailViewModel.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// ViewModel for the repository detail screen
@Observable
final class RepositoryDetailViewModel {
    let repository: Repository

    var formattedStars: String {
        return self.formatNumber(self.repository.stargazersCount)
    }

    var formattedForks: String {
        return self.formatNumber(self.repository.forksCount)
    }

    var formattedDate: String {
        return self.formatDate(self.repository.updatedAt)
    }

    var languageDisplay: String {
        return self.repository.language ?? "Unknown"
    }

    init(repository: Repository) {
        self.repository = repository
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
