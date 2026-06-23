//
//  Repository.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol defining the interface for a Github repository model
/// Allows for dependency inversion and easier testing with mock implementations
protocol RepositoryProtocol {
    associatedtype OwnerType: OwnerProtocol

    var id: Int { get }
    var name: String { get }
    var fullName: String { get }
    var description: String? { get }
    var owner: OwnerType { get }
    var stargazersCount: Int { get }
    var forksCount: Int { get }
    var language: String? { get }
    var updatedAt: String { get }
    var htmlUrl: String { get }
}

/// Domain model representing a Github repository
/// This is the internal representation used throughout the app
struct Repository: RepositoryProtocol, Codable, Identifiable {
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
