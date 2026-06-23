//
//  OwnerDTOTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

/// Tests for OwnerDTO and its toDomain() mapper extension
final class OwnerDTOTests: XCTestCase {

    func testToDomain_ValidDTO_ReturnsCorrectDomainModel() {
        // Given
        let dto = OwnerDTO(
            id: 12345,
            login: "octocat",
            avatarUrl: "https://avatars.githubusercontent.com/u/12345"
        )

        // When
        let domain = dto.toDomain()

        // Then
        XCTAssertEqual(domain.id, 12345)
        XCTAssertEqual(domain.login, "octocat")
        XCTAssertEqual(domain.avatarUrl, "https://avatars.githubusercontent.com/u/12345")
    }

    func testToDomain_DifferentUsers_MapsCorrectly() {
        // Given
        let dto1 = OwnerDTO(id: 1, login: "user1", avatarUrl: "https://example.com/1")
        let dto2 = OwnerDTO(id: 2, login: "user2", avatarUrl: "https://example.com/2")
        let dto3 = OwnerDTO(id: 3, login: "org-name", avatarUrl: "https://example.com/org")

        // When
        let domain1 = dto1.toDomain()
        let domain2 = dto2.toDomain()
        let domain3 = dto3.toDomain()

        // Then
        XCTAssertEqual(domain1.id, 1)
        XCTAssertEqual(domain1.login, "user1")
        XCTAssertEqual(domain2.id, 2)
        XCTAssertEqual(domain2.login, "user2")
        XCTAssertEqual(domain3.id, 3)
        XCTAssertEqual(domain3.login, "org-name")
    }

    func testToDomain_SpecialCharactersInLogin_MapsCorrectly() {
        // Given
        let dto = OwnerDTO(
            id: 999,
            login: "user-name_123",
            avatarUrl: "https://avatars.githubusercontent.com/u/999"
        )

        // When
        let domain = dto.toDomain()

        // Then
        XCTAssertEqual(domain.login, "user-name_123")
    }
}
