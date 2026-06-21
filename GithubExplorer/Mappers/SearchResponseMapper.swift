//
//  SearchResponseMapper.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Mapper for converting between SearchResponse DTOs and domain models
enum SearchResponseMapper {

    /// Converts a SearchResponseDTO from the API to a domain SearchResponse model
    /// - Parameter dto: The SearchResponseDTO from the API
    /// - Returns: A domain SearchResponse model
    static func toDomain(_ dto: SearchResponseDTO) -> SearchResponse {
        return SearchResponse(
            totalCount: dto.totalCount,
            incompleteResults: dto.incompleteResults,
            items: RepositoryMapper.toDomain(dto.items)
        )
    }
}
