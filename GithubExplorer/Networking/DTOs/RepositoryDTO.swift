//
//  RepositoryDTO.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Data Transfer Object representing a Github repository from the API
/// This matches the exact structure returned by the Github API
struct RepositoryDTO: Codable {
    let id: Int
    let name: String
    let fullName: String
    let description: String?
    let owner: OwnerDTO
    let stargazersCount: Int
    let forksCount: Int
    let language: String?
    let updatedAt: String
    let htmlUrl: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case owner
        case language
        case fullName = "full_name"
        case stargazersCount = "stargazers_count"
        case forksCount = "forks_count"
        case updatedAt = "updated_at"
        case htmlUrl = "html_url"
    }
}
