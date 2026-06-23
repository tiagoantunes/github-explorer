//
//  RepositoryDTO.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 23/06/2026.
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

// MARK: - Mapper
extension RepositoryDTO {
    /// Converts this DTO to a domain Repository model
    /// - Returns: A domain Repository model
    func toDomain() -> Repository {
        return Repository(
            id: self.id,
            name: self.name,
            fullName: self.fullName,
            description: self.description,
            owner: self.owner.toDomain(),
            stargazersCount: self.stargazersCount,
            forksCount: self.forksCount,
            language: self.language,
            updatedAt: self.updatedAt,
            htmlUrl: self.htmlUrl
        )
    }
}

// MARK: - Collection Mapping
extension Array where Element == RepositoryDTO {
    /// Converts an array of RepositoryDTOs to domain Repository models
    /// - Returns: Array of domain Repository models
    func toDomain() -> [Repository] {
        return self.map { $0.toDomain() }
    }
}
