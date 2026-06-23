//
//  ViewState.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 23/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Generic view state for list screens with content, loading, empty, and error states
enum ViewState<Content> {
    case loading
    case content(Content, pagination: PaginationState)
    case contentWithRefreshError(Content, errorMessage: String, pagination: PaginationState)
    case empty(EmptyState)
    case error(ErrorState)

    struct EmptyState {
        let title: String
        let message: String
        let iconName: String
    }

    struct ErrorState {
        let title: String
        let message: String
        let iconName: String
        let canRetry: Bool
    }
}
