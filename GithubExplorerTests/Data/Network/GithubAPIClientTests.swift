//
//  GithubAPIClientTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class GithubAPIClientTests: XCTestCase {
    var sut: GithubAPIClient!
    var mockSession: URLSession!

    override func setUp() {
        super.setUp()

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        self.mockSession = URLSession(configuration: configuration)
        self.sut = GithubAPIClient(session: self.mockSession)
    }

    override func tearDown() {
        self.sut = nil
        self.mockSession = nil
        MockURLProtocol.requestHandler = nil
        super.tearDown()
    }

    // MARK: - Fetch Public Repositories Tests

    func testFetchPublicRepositories_Success() async throws {
        // GIVEN
        // fetchPublicRepositories now uses search API, so return SearchResponse format
        let mockData = self.createMockSearchResponseData()
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, mockData)
        }

        // WHEN
        let repositories = try await self.sut.fetchPublicRepositories(since: 0)

        // THEN
        XCTAssertEqual(repositories.count, 1, "Should return 1 repository from search")
        XCTAssertEqual(repositories[0].name, "swift")
        XCTAssertEqual(repositories[0].owner.login, "apple")
        XCTAssertEqual(repositories[0].stargazersCount, 67000)
    }

    func testFetchPublicRepositories_InvalidResponse() async {
        // GIVEN
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 500,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        // WHEN/THEN
        do {
            _ = try await self.sut.fetchPublicRepositories(since: 0)
            XCTFail("Should throw NetworkError.invalidResponse")
        } catch let error as NetworkError {
            if case .invalidResponse = error {
                XCTAssert(true)
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchPublicRepositories_RateLimitExceeded() async {
        // GIVEN
        let resetTime = Date().addingTimeInterval(3600)
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 403,
                httpVersion: nil,
                headerFields: ["X-RateLimit-Reset": "\(Int(resetTime.timeIntervalSince1970))"]
            )!
            return (response, Data())
        }

        // WHEN/THEN
        do {
            _ = try await self.sut.fetchPublicRepositories(since: 0)
            XCTFail("Should throw NetworkError.rateLimitExceeded")
        } catch let error as NetworkError {
            if case .rateLimitExceeded(let time) = error {
                XCTAssertEqual(time.timeIntervalSince1970, resetTime.timeIntervalSince1970, accuracy: 1.0)
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchPublicRepositories_DecodingError() async {
        // GIVEN
        let invalidJSON = "{\"invalid\": \"json\"}".data(using: .utf8)!
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, invalidJSON)
        }

        // WHEN/THEN
        do {
            _ = try await self.sut.fetchPublicRepositories(since: 0)
            XCTFail("Should throw NetworkError.decodingError")
        } catch let error as NetworkError {
            if case .decodingError = error {
                XCTAssert(true)
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Search Repositories Tests

    func testSearchRepositories_Success() async throws {
        // GIVEN
        let mockData = self.createMockSearchResponseData()
        MockURLProtocol.requestHandler = { request in
            XCTAssertTrue(request.url?.absoluteString.contains("search/repositories") ?? false)
            XCTAssertTrue(request.url?.absoluteString.contains("language:Swift") ?? false)

            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, mockData)
        }

        // WHEN
        let repositories = try await self.sut.searchRepositories(language: "Swift")

        // THEN
        XCTAssertEqual(repositories.count, 1, "Should return 1 repository from search")
        XCTAssertEqual(repositories[0].name, "swift")
        XCTAssertEqual(repositories[0].language, "Swift")
    }

    func testSearchRepositories_InvalidLanguage_Returns422WithEmptyResults() async throws {
        // GIVEN - HTTP 422 is returned for invalid language (e.g., "Javaa")
        MockURLProtocol.requestHandler = { request in
            XCTAssertTrue(request.url?.absoluteString.contains("search/repositories") ?? false)
            XCTAssertTrue(request.url?.absoluteString.contains("language:Javaa") ?? false)

            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 422,
                httpVersion: nil,
                headerFields: nil
            )!
            // Github returns error JSON for 422, but we don't need to parse it
            return (response, Data())
        }

        // WHEN
        let repositories = try await self.sut.searchRepositories(language: "Javaa")

        // THEN - Should return empty array, not throw error
        XCTAssertEqual(repositories.count, 0, "Should return empty array for invalid language")
    }

    // MARK: - Helper Methods

    private func createMockRepositoriesData() -> Data {
        let json = """
        [
            {
                "id": 8514,
                "name": "rails",
                "full_name": "rails/rails",
                "description": "Ruby on Rails",
                "owner": {
                    "id": 4223,
                    "login": "rails",
                    "avatar_url": "https://avatars.githubusercontent.com/u/4223"
                },
                "stargazers_count": 55000,
                "forks_count": 21000,
                "language": "Ruby",
                "updated_at": "2026-06-19T10:00:00Z",
                "html_url": "https://github.com/rails/rails"
            },
            {
                "id": 27729,
                "name": "rust",
                "full_name": "rust-lang/rust",
                "description": "The Rust Programming Language",
                "owner": {
                    "id": 5430905,
                    "login": "rust-lang",
                    "avatar_url": "https://avatars.githubusercontent.com/u/5430905"
                },
                "stargazers_count": 95000,
                "forks_count": 12000,
                "language": "Rust",
                "updated_at": "2026-06-19T11:00:00Z",
                "html_url": "https://github.com/rust-lang/rust"
            }
        ]
        """
        return json.data(using: .utf8)!
    }

    private func createMockSearchResponseData() -> Data {
        let json = """
        {
            "total_count": 1,
            "incomplete_results": false,
            "items": [
                {
                    "id": 44838949,
                    "name": "swift",
                    "full_name": "apple/swift",
                    "description": "The Swift Programming Language",
                    "owner": {
                        "id": 10639145,
                        "login": "apple",
                        "avatar_url": "https://avatars.githubusercontent.com/u/10639145"
                    },
                    "stargazers_count": 67000,
                    "forks_count": 10000,
                    "language": "Swift",
                    "updated_at": "2026-06-19T12:00:00Z",
                    "html_url": "https://github.com/apple/swift"
                }
            ]
        }
        """
        return json.data(using: .utf8)!
    }
}
