//
//  RepositoryMapper.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Mapper for converting between Repository DTOs and domain models
enum RepositoryMapper {

    /// Converts a RepositoryDTO from the API to a domain Repository model
    /// - Parameter dto: The RepositoryDTO from the API
    /// - Returns: A domain Repository model
    static func toDomain(_ dto: RepositoryDTO) -> Repository {
        return Repository(
            id: dto.id,
            name: dto.name,
            fullName: dto.fullName,
            description: dto.description,
            owner: OwnerMapper.toDomain(dto.owner),
            stargazersCount: dto.stargazersCount,
            forksCount: dto.forksCount,
            language: dto.language,
            updatedAt: dto.updatedAt,
            htmlUrl: dto.htmlUrl
        )
    }

    /// Converts an array of RepositoryDTOs to domain Repository models
    /// - Parameter dtos: Array of RepositoryDTOs from the API
    /// - Returns: Array of domain Repository models
    static func toDomain(_ dtos: [RepositoryDTO]) -> [Repository] {
        return dtos.map { toDomain($0) }
    }
}
