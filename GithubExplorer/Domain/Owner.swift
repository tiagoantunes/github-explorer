//
//  Owner.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol defining the interface for a Github repository owner
/// Allows for dependency inversion and easier testing with mock implementations
protocol OwnerProtocol {
    var id: Int { get }
    var login: String { get }
    var avatarUrl: String { get }
}

/// Domain model representing a Github repository owner (user or organization)
/// This is the internal representation used throughout the app
struct Owner: OwnerProtocol, Codable, Identifiable {
    let id: Int
    let login: String
    let avatarUrl: String

    // Codable conformance kept for caching (UserDefaults storage)
    enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarUrl
    }
}
