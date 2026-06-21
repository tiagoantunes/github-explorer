//
//  OwnerMapper.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Mapper for converting between Owner DTOs and domain models
enum OwnerMapper {

    /// Converts an OwnerDTO from the API to a domain Owner model
    /// - Parameter dto: The OwnerDTO from the API
    /// - Returns: A domain Owner model
    static func toDomain(_ dto: OwnerDTO) -> Owner {
        return Owner(
            id: dto.id,
            login: dto.login,
            avatarUrl: dto.avatarUrl
        )
    }
}
