//
//  Repository.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Domain model representing a Github repository
/// This is the internal representation used throughout the app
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

    // Codable conformance kept for caching (UserDefaults storage)
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case owner
        case language
        case fullName
        case stargazersCount
        case forksCount
        case updatedAt
        case htmlUrl
    }
}
