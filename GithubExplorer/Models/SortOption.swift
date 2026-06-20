//
//  SortOption.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Sort options for repository lists
enum SortOption: String, CaseIterable, Equatable {
    case stars
    case forks
    case updated

    /// Human-readable display name
    var displayName: String {
        switch self {
        case .stars: return "Stars"
        case .forks: return "Forks"
        case .updated: return "Last Updated"
        }
    }

    /// SF Symbol icon name
    var iconName: String {
        switch self {
        case .stars: return "star.fill"
        case .forks: return "tuningfork"
        case .updated: return "clock.fill"
        }
    }

    /// API parameter value
    var apiValue: String {
        return self.rawValue
    }
}
