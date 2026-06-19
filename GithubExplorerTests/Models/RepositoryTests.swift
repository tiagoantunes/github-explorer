//
//  RepositoryTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class RepositoryTests: XCTestCase {

    func testRepository_DecodingFromJSON_Success() throws {
        // GIVEN
        let json = """
        {
            "id": 123,
            "name": "test-repo",
            "full_name": "owner/test-repo",
            "description": "A test repository",
            "owner": {
                "id": 456,
                "login": "testuser",
                "avatar_url": "https://example.com/avatar.jpg"
            },
            "stargazers_count": 100,
            "forks_count": 25,
            "language": "Swift",
            "updated_at": "2026-06-19T10:00:00Z",
            "html_url": "https://github.com/owner/test-repo"
        }
        """
        let data = json.data(using: .utf8)!

        // WHEN
        let repository = try JSONDecoder().decode(Repository.self, from: data)

        // THEN
        XCTAssertEqual(repository.id, 123)
        XCTAssertEqual(repository.name, "test-repo")
        XCTAssertEqual(repository.fullName, "owner/test-repo")
        XCTAssertEqual(repository.description, "A test repository")
        XCTAssertEqual(repository.owner.id, 456)
        XCTAssertEqual(repository.owner.login, "testuser")
        XCTAssertEqual(repository.owner.avatarUrl, "https://example.com/avatar.jpg")
        XCTAssertEqual(repository.stargazersCount, 100)
        XCTAssertEqual(repository.forksCount, 25)
        XCTAssertEqual(repository.language, "Swift")
        XCTAssertEqual(repository.updatedAt, "2026-06-19T10:00:00Z")
        XCTAssertEqual(repository.htmlUrl, "https://github.com/owner/test-repo")
    }

    func testRepository_DecodingWithNullableFields() throws {
        // GIVEN
        let json = """
        {
            "id": 123,
            "name": "test-repo",
            "full_name": "owner/test-repo",
            "description": null,
            "owner": {
                "id": 456,
                "login": "testuser",
                "avatar_url": "https://example.com/avatar.jpg"
            },
            "stargazers_count": 0,
            "forks_count": 0,
            "language": null,
            "updated_at": "2026-06-19T10:00:00Z",
            "html_url": "https://github.com/owner/test-repo"
        }
        """
        let data = json.data(using: .utf8)!

        // WHEN
        let repository = try JSONDecoder().decode(Repository.self, from: data)

        // THEN
        XCTAssertNil(repository.description, "Description should be nil")
        XCTAssertNil(repository.language, "Language should be nil")
        XCTAssertEqual(repository.stargazersCount, 0)
        XCTAssertEqual(repository.forksCount, 0)
    }

    func testRepository_Encoding() throws {
        // GIVEN
        let owner = Owner(id: 456, login: "testuser", avatarUrl: "https://example.com/avatar.jpg")
        let repository = Repository(
            id: 123,
            name: "test-repo",
            fullName: "owner/test-repo",
            description: "A test repository",
            owner: owner,
            stargazersCount: 100,
            forksCount: 25,
            language: "Swift",
            updatedAt: "2026-06-19T10:00:00Z",
            htmlUrl: "https://github.com/owner/test-repo"
        )

        // WHEN
        let data = try JSONEncoder().encode(repository)
        let decoded = try JSONDecoder().decode(Repository.self, from: data)

        // THEN
        XCTAssertEqual(decoded.id, repository.id)
        XCTAssertEqual(decoded.name, repository.name)
        XCTAssertEqual(decoded.owner.login, repository.owner.login)
    }
}
