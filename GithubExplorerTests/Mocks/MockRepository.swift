//
//  MockRepository.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 22/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation
@testable import GithubExplorer

/// Mock implementation of RepositoryProtocol for testing
/// Demonstrates protocol abstraction benefits - lightweight test doubles without full object construction
struct MockRepository: RepositoryProtocol {
    typealias OwnerType = MockOwner

    var id: Int
    var name: String
    var fullName: String
    var description: String?
    var owner: MockOwner
    var stargazersCount: Int
    var forksCount: Int
    var language: String?
    var updatedAt: String
    var htmlUrl: String

    /// Creates a mock repository with minimal required data
    static func make(
        id: Int = 1,
        name: String = "test-repo",
        owner: MockOwner = .make(),
        stars: Int = 100
    ) -> MockRepository {
        return MockRepository(
            id: id,
            name: name,
            fullName: "\(owner.login)/\(name)",
            description: "Test repository",
            owner: owner,
            stargazersCount: stars,
            forksCount: 10,
            language: "Swift",
            updatedAt: "2026-06-25T00:00:00Z",
            htmlUrl: "https://github.com/\(owner.login)/\(name)"
        )
    }
}

/// Mock implementation of OwnerProtocol for testing
struct MockOwner: OwnerProtocol {
    var id: Int
    var login: String
    var avatarUrl: String

    /// Creates a mock owner with minimal required data
    static func make(
        id: Int = 1,
        login: String = "testuser",
        avatarUrl: String = "https://example.com/avatar.jpg"
    ) -> MockOwner {
        return MockOwner(id: id, login: login, avatarUrl: avatarUrl)
    }
}
