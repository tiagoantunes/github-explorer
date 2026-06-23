//
//  SearchResponse.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Domain model for search results
/// Mapped from SearchResponseDTO after API call
struct SearchResponse {
    let totalCount: Int
    let incompleteResults: Bool
    let items: [Repository]
}
