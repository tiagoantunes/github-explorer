//
//  Repository.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Represents a Github repository with its metadata
struct Repository: Codable, Identifiable {
    let id: Int
    let name: String
    let fullName: String
    let description: String?
    let owner: Owner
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
