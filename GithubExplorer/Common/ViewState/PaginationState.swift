//
//  PaginationState.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 23/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Represents the pagination state for list screens
enum PaginationState: Equatable {
    case idle
    case loading
    case error(message: String)
    case reachedEnd
}
