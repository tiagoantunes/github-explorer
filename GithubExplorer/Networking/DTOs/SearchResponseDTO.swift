//
//  SearchResponseDTO.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Data Transfer Object representing Github's search API response
/// This matches the exact structure returned by the Github API
struct SearchResponseDTO: Codable {
    let totalCount: Int
    let incompleteResults: Bool
    let items: [RepositoryDTO]

    enum CodingKeys: String, CodingKey {
        case totalCount = "total_count"
        case incompleteResults = "incomplete_results"
        case items
    }
}
