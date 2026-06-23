//
//  OwnerDTO.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Data Transfer Object representing a Github repository owner from the API
/// This matches the exact structure returned by the Github API
struct OwnerDTO: Codable {
    let id: Int
    let login: String
    let avatarUrl: String

    enum CodingKeys: String, CodingKey {
        case id
        case login
        case avatarUrl = "avatar_url"
    }
}

// MARK: - Mapper
extension OwnerDTO {
    /// Converts this DTO to a domain Owner model
    /// - Returns: A domain Owner model
    func toDomain() -> Owner {
        return Owner(
            id: self.id,
            login: self.login,
            avatarUrl: self.avatarUrl
        )
    }
}
