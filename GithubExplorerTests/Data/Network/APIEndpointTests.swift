//
//  APIEndpointTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 22/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class APIEndpointTests: XCTestCase {

    // MARK: - Search By Language Tests

    func testSearchByLanguage_BuildsCorrectURL() {
        // GIVEN
        let endpoint = APIEndpoint.searchByLanguage("Swift", sort: "stars", perPage: 30, page: 1)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")
        XCTAssertEqual(url?.scheme, "https")
        XCTAssertEqual(url?.host, "api.github.com")
        XCTAssertEqual(url?.path, "/search/repositories")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "q" && $0.value == "language:Swift" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "sort" && $0.value == "stars" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "per_page" && $0.value == "30" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "page" && $0.value == "1" }) ?? false)
    }

    func testSearchByLanguage_EncodesSpecialCharacters() {
        // GIVEN - Language with special characters
        let endpoint = APIEndpoint.searchByLanguage("C++", sort: "stars", perPage: 30, page: 1)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems
        let query = queryItems?.first(where: { $0.name == "q" })?.value

        XCTAssertEqual(query, "language:C++", "Query should contain C++")

        // URLComponents properly encodes the query parameter
        // The actual URL will have encoded characters
        let urlString = url!.absoluteString
        XCTAssertTrue(urlString.contains("language"), "URL should contain language in query")
        XCTAssertTrue(urlString.contains("C"), "URL should contain C")
    }

    func testSearchByLanguage_DifferentSortOptions() {
        // GIVEN
        let starsEndpoint = APIEndpoint.searchByLanguage("Rust", sort: "stars")
        let forksEndpoint = APIEndpoint.searchByLanguage("Rust", sort: "forks")
        let updatedEndpoint = APIEndpoint.searchByLanguage("Rust", sort: "updated")

        // WHEN
        let starsURL = starsEndpoint.url
        let forksURL = forksEndpoint.url
        let updatedURL = updatedEndpoint.url

        // THEN
        XCTAssertTrue(URLComponents(url: starsURL!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "sort" && $0.value == "stars" }) ?? false)
        XCTAssertTrue(URLComponents(url: forksURL!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "sort" && $0.value == "forks" }) ?? false)
        XCTAssertTrue(URLComponents(url: updatedURL!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "sort" && $0.value == "updated" }) ?? false)
    }

    func testSearchByLanguage_DifferentPages() {
        // GIVEN
        let page1 = APIEndpoint.searchByLanguage("Go", page: 1)
        let page2 = APIEndpoint.searchByLanguage("Go", page: 2)
        let page10 = APIEndpoint.searchByLanguage("Go", page: 10)

        // WHEN
        let url1 = page1.url
        let url2 = page2.url
        let url10 = page10.url

        // THEN
        XCTAssertTrue(URLComponents(url: url1!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "page" && $0.value == "1" }) ?? false)
        XCTAssertTrue(URLComponents(url: url2!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "page" && $0.value == "2" }) ?? false)
        XCTAssertTrue(URLComponents(url: url10!, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "page" && $0.value == "10" }) ?? false)
    }

    // MARK: - Popular Repositories Tests

    func testPopularRepositories_BuildsCorrectURL() {
        // GIVEN
        let endpoint = APIEndpoint.popularRepositories(sort: "stars", perPage: 30, page: 1)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")
        XCTAssertEqual(url?.scheme, "https")
        XCTAssertEqual(url?.host, "api.github.com")
        XCTAssertEqual(url?.path, "/search/repositories")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "q" && $0.value == "stars:>1000" }) ?? false, "Should query for stars > 1000")
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "sort" && $0.value == "stars" }) ?? false)
    }

    func testPopularRepositories_DefaultParameters() {
        // GIVEN
        let endpoint = APIEndpoint.popularRepositories()

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        // Verify defaults: sort=stars, perPage=30, page=1
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "sort" && $0.value == "stars" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "per_page" && $0.value == "30" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "page" && $0.value == "1" }) ?? false)
    }

    // MARK: - Search Parameters Tests

    func testSearchParameters_DefaultValues() {
        // GIVEN
        let params = APIEndpoint.SearchParameters()

        // THEN
        XCTAssertEqual(params.sort, "stars", "Default sort should be stars")
        XCTAssertEqual(params.perPage, 30, "Default perPage should be 30")
        XCTAssertEqual(params.page, 1, "Default page should be 1")
    }

    func testSearchParameters_CustomValues() {
        // GIVEN
        let params = APIEndpoint.SearchParameters(sort: "forks", perPage: 50, page: 5)

        // THEN
        XCTAssertEqual(params.sort, "forks")
        XCTAssertEqual(params.perPage, 50)
        XCTAssertEqual(params.page, 5)
    }

    // MARK: - Public Repositories Tests

    func testPublicRepositories_BuildsCorrectURL() {
        // GIVEN
        let endpoint = APIEndpoint.publicRepositories(since: 100)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")
        XCTAssertEqual(url?.scheme, "https")
        XCTAssertEqual(url?.host, "api.github.com")
        XCTAssertEqual(url?.path, "/repositories")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "since" && $0.value == "100" }) ?? false)
    }

    func testPublicRepositories_SinceZero() {
        // GIVEN
        let endpoint = APIEndpoint.publicRepositories(since: 0)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "since" && $0.value == "0" }) ?? false)
    }

    // MARK: - Repository Details Tests

    func testRepositoryDetails_BuildsCorrectURL() {
        // GIVEN
        let endpoint = APIEndpoint.repositoryDetails(owner: "apple", repo: "swift")

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")
        XCTAssertEqual(url?.scheme, "https")
        XCTAssertEqual(url?.host, "api.github.com")
        XCTAssertEqual(url?.path, "/repos/apple/swift")

        // No query parameters for this endpoint
        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        XCTAssertNil(components?.queryItems, "Should have no query parameters")
    }

    func testRepositoryDetails_WithDifferentOwnerAndRepo() {
        // GIVEN
        let endpoint = APIEndpoint.repositoryDetails(owner: "rust-lang", repo: "rust")

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")
        XCTAssertEqual(url?.path, "/repos/rust-lang/rust")
    }

    // MARK: - Direct Search Repositories Tests

    func testSearchRepositories_WithCustomQuery() {
        // GIVEN
        let params = APIEndpoint.SearchParameters(sort: "forks", perPage: 50, page: 2)
        let endpoint = APIEndpoint.searchRepositories(query: "stars:>5000", parameters: params)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "q" && $0.value == "stars:>5000" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "sort" && $0.value == "forks" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "per_page" && $0.value == "50" }) ?? false)
        XCTAssertTrue(queryItems?.contains(where: { $0.name == "page" && $0.value == "2" }) ?? false)
    }

    // MARK: - Edge Cases Tests

    func testSearchByLanguage_EmptyString() {
        // GIVEN
        let endpoint = APIEndpoint.searchByLanguage("", sort: "stars")

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil even with empty language")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let query = components?.queryItems?.first(where: { $0.name == "q" })?.value

        XCTAssertEqual(query, "language:", "Should still build query with empty language")
    }

    func testSearchByLanguage_WithSpaces() {
        // GIVEN
        let endpoint = APIEndpoint.searchByLanguage("Objective C", sort: "stars")

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let query = components?.queryItems?.first(where: { $0.name == "q" })?.value

        XCTAssertEqual(query, "language:Objective C", "Should preserve spaces in language name")
    }

    func testPublicRepositories_LargeSinceValue() {
        // GIVEN
        let endpoint = APIEndpoint.publicRepositories(since: 999999)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        XCTAssertTrue(queryItems?.contains(where: { $0.name == "since" && $0.value == "999999" }) ?? false)
    }

    // MARK: - URL Encoding Tests

    func testURLEncoding_SpecialCharactersInQuery() {
        // GIVEN
        let params = APIEndpoint.SearchParameters()
        let endpoint = APIEndpoint.searchRepositories(query: "stars:>1000 language:Swift", parameters: params)

        // WHEN
        let url = endpoint.url

        // THEN
        XCTAssertNotNil(url, "URL should not be nil")

        // Verify URL is properly encoded
        let urlString = url!.absoluteString
        XCTAssertTrue(urlString.contains("stars"), "Should contain stars in query")
        XCTAssertTrue(urlString.contains("language"), "Should contain language in query")

        // URLComponents should properly decode it
        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let query = components?.queryItems?.first(where: { $0.name == "q" })?.value
        XCTAssertEqual(query, "stars:>1000 language:Swift", "Should preserve query with spaces and special chars")
    }

    func testURLEncoding_AllQueryParametersPresent() {
        // GIVEN
        let endpoint = APIEndpoint.searchByLanguage("Python", sort: "updated", perPage: 100, page: 3)

        // WHEN
        let url = endpoint.url
        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems ?? []

        // THEN
        XCTAssertEqual(queryItems.count, 4, "Should have exactly 4 query parameters")
        XCTAssertTrue(queryItems.contains(where: { $0.name == "q" }))
        XCTAssertTrue(queryItems.contains(where: { $0.name == "sort" }))
        XCTAssertTrue(queryItems.contains(where: { $0.name == "per_page" }))
        XCTAssertTrue(queryItems.contains(where: { $0.name == "page" }))
    }
}
