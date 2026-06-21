//
//  RepositoryMapperTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoryMapperTests: XCTestCase {

    // MARK: - Single DTO Mapping

    func testToDomain_ValidDTO_ReturnsCorrectDomainModel() {
        // Given
        let ownerDTO = OwnerDTO(
            id: 1,
            login: "octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/1"
        )

        let dto = RepositoryDTO(
            id: 123,
            name: "test-repo",
            fullName: "octocat/test-repo",
            description: "A test repository",
            owner: ownerDTO,
            stargazersCount: 1000,
            forksCount: 500,
            language: "Swift",
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/octocat/test-repo"
        )

        // When
        let domain = RepositoryMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.id, 123)
        XCTAssertEqual(domain.name, "test-repo")
        XCTAssertEqual(domain.fullName, "octocat/test-repo")
        XCTAssertEqual(domain.description, "A test repository")
        XCTAssertEqual(domain.owner.id, 1)
        XCTAssertEqual(domain.owner.login, "octocat")
        XCTAssertEqual(domain.owner.avatarUrl, "https://avatars.githubusercontent.com/u/1")
        XCTAssertEqual(domain.stargazersCount, 1000)
        XCTAssertEqual(domain.forksCount, 500)
        XCTAssertEqual(domain.language, "Swift")
        XCTAssertEqual(domain.updatedAt, "2026-06-24T10:00:00Z")
        XCTAssertEqual(domain.htmlUrl, "https://github.com/octocat/test-repo")
    }

    func testToDomain_NullableFields_HandlesNullCorrectly() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "user", avatarUrl: "https://example.com")
        let dto = RepositoryDTO(
            id: 456,
            name: "minimal-repo",
            fullName: "user/minimal-repo",
            description: nil, // Null description
            owner: ownerDTO,
            stargazersCount: 0,
            forksCount: 0,
            language: nil, // Null language
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/user/minimal-repo"
        )

        // When
        let domain = RepositoryMapper.toDomain(dto)

        // Then
        XCTAssertNil(domain.description)
        XCTAssertNil(domain.language)
        XCTAssertEqual(domain.id, 456)
        XCTAssertEqual(domain.name, "minimal-repo")
    }

    // MARK: - Array Mapping

    func testToDomain_EmptyArray_ReturnsEmptyArray() {
        // Given
        let dtos: [RepositoryDTO] = []

        // When
        let domains = RepositoryMapper.toDomain(dtos)

        // Then
        XCTAssertTrue(domains.isEmpty)
    }

    func testToDomain_ArrayOfDTOs_ReturnsSameSizeArray() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "owner", avatarUrl: "https://example.com")
        let dtos = [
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
            ),
            RepositoryDTO(
                id: 3, name: "repo3", fullName: "owner/repo3", description: nil,
                owner: ownerDTO, stargazersCount: 300, forksCount: 150,
                language: nil, updatedAt: "2026-06-24T12:00:00Z",
                htmlUrl: "https://github.com/owner/repo3"
            )
        ]

        // When
        let domains = RepositoryMapper.toDomain(dtos)

        // Then
        XCTAssertEqual(domains.count, 3)
        XCTAssertEqual(domains[0].id, 1)
        XCTAssertEqual(domains[0].name, "repo1")
        XCTAssertEqual(domains[0].language, "Swift")
        XCTAssertEqual(domains[1].id, 2)
        XCTAssertEqual(domains[1].name, "repo2")
        XCTAssertEqual(domains[1].language, "Rust")
        XCTAssertEqual(domains[2].id, 3)
        XCTAssertEqual(domains[2].name, "repo3")
        XCTAssertNil(domains[2].language)
    }

    // MARK: - Edge Cases

    func testToDomain_ZeroCounts_MapsCorrectly() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "user", avatarUrl: "https://example.com")
        let dto = RepositoryDTO(
            id: 789,
            name: "new-repo",
            fullName: "user/new-repo",
            description: "New repository",
            owner: ownerDTO,
            stargazersCount: 0,
            forksCount: 0,
            language: "Python",
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/user/new-repo"
        )

        // When
        let domain = RepositoryMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.stargazersCount, 0)
        XCTAssertEqual(domain.forksCount, 0)
    }

    func testToDomain_LargeCounts_MapsCorrectly() {
        // Given
        let ownerDTO = OwnerDTO(id: 1, login: "popular", avatarUrl: "https://example.com")
        let dto = RepositoryDTO(
            id: 999,
            name: "viral-repo",
            fullName: "popular/viral-repo",
            description: "Very popular repository",
            owner: ownerDTO,
            stargazersCount: 1_000_000,
            forksCount: 500_000,
            language: "JavaScript",
            updatedAt: "2026-06-24T10:00:00Z",
            htmlUrl: "https://github.com/popular/viral-repo"
        )

        // When
        let domain = RepositoryMapper.toDomain(dto)

        // Then
        XCTAssertEqual(domain.stargazersCount, 1_000_000)
        XCTAssertEqual(domain.forksCount, 500_000)
    }
}
