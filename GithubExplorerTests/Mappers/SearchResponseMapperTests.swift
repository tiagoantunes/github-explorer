//
//  SearchResponseMapperTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class SearchResponseMapperTests: XCTestCase {

    func testToDomain_ValidDTO_ReturnsCorrectDomainModel() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "owner", avatarUrl: "https://example.com")
        let repositoryDTOs = [
            RepositoryDTO(
                id: 1, name: "repo1", fullName: "owner/repo1", description: "First",
                owner: ownerDTO, stargazersCount: 100, forksCount: 50,
                language: "Swift", updatedAt: "2026-06-24T10:00:00Z",
                htmlUrl: "https://github.com/owner/repo1"
            ),
            RepositoryDTO(
                id: 2, name: "repo2", fullName: "owner/repo2", description: "Second",
                owner: ownerDTO, stargazersCount: 200, forksCount: 100,
                language: "Rust", updatedAt: "2026-06-24T11:00:00Z",
                htmlUrl: "https://github.com/owner/repo2"
            )
        ]

        let dto = SearchResponseDTO(
            totalCount: 2,
            incompleteResults: false,
            items: repositoryDTOs
        )

        // When
        let domain = SearchResponseMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.totalCount, 2)
        XCTAssertFalse(domain.incompleteResults)
        XCTAssertEqual(domain.items.count, 2)
        XCTAssertEqual(domain.items[0].id, 1)
        XCTAssertEqual(domain.items[0].name, "repo1")
        XCTAssertEqual(domain.items[1].id, 2)
        XCTAssertEqual(domain.items[1].name, "repo2")
    }

    func testToDomain_EmptyResults_ReturnsEmptyArray() {
        // Given
        let dto = SearchResponseDTO(
            totalCount: 0,
            incompleteResults: false,
            items: []
        )

        // When
        let domain = SearchResponseMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.totalCount, 0)
        XCTAssertFalse(domain.incompleteResults)
        XCTAssertTrue(domain.items.isEmpty)
    }

    func testToDomain_IncompleteResults_MapsCorrectly() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "owner", avatarUrl: "https://example.com")
        let repositoryDTO = RepositoryDTO(
            id: 1, name: "repo", fullName: "owner/repo", description: nil,
            owner: ownerDTO, stargazersCount: 0, forksCount: 0,
            language: nil, updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/owner/repo"
        )

        let dto = SearchResponseDTO(
            totalCount: 1000,
            incompleteResults: true,
            items: [repositoryDTO]
        )

        // When
        let domain = SearchResponseMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.totalCount, 1000)
        XCTAssertTrue(domain.incompleteResults)
        XCTAssertEqual(domain.items.count, 1)
    }

    func testToDomain_LargeTotalCount_MapsCorrectly() {
        // Given
        let dto = SearchResponseDTO(
            totalCount: 999_999,
            incompleteResults: false,
            items: []
        )

        // When
        let domain = SearchResponseMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.totalCount, 999_999)
    }
}
