//
//  NetworkErrorTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class NetworkErrorTests: XCTestCase {

    func testInvalidURL_ErrorDescription() {
        // GIVEN
        let error = NetworkError.invalidURL

        // WHEN
        let description = error.errorDescription

        // THEN
        XCTAssertEqual(description, "Invalid URL")
    }

    func testInvalidResponse_ErrorDescription() {
        // GIVEN
        let error = NetworkError.invalidResponse

        // WHEN
        let description = error.errorDescription

        // THEN
        XCTAssertEqual(description, "Invalid response from server")
    }

    func testRateLimitExceeded_ErrorDescription() {
        // GIVEN
        let resetTime = Date(timeIntervalSince1970: 1718812800) // 2026-06-19 16:00:00
        let error = NetworkError.rateLimitExceeded(resetTime: resetTime)

        // WHEN
        let description = error.errorDescription

        // THEN
        XCTAssertNotNil(description)
        XCTAssertTrue(description?.contains("Rate limit exceeded") ?? false, "Should contain rate limit message")
        XCTAssertTrue(description?.contains("Try again after") ?? false, "Should contain retry time")
    }

    func testDecodingError_ErrorDescription() {
        // GIVEN
        let underlyingError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "Test decoding error"])
        let error = NetworkError.decodingError(underlyingError)

        // WHEN
        let description = error.errorDescription

        // THEN
        XCTAssertNotNil(description)
        XCTAssertTrue(description?.contains("Failed to decode response") ?? false, "Should contain decode failure message")
        XCTAssertTrue(description?.contains("Test decoding error") ?? false, "Should contain underlying error description")
    }

    func testNetworkError_ErrorDescription() {
        // GIVEN
        let underlyingError = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet, userInfo: [NSLocalizedDescriptionKey: "No internet connection"])
        let error = NetworkError.networkError(underlyingError)

        // WHEN
        let description = error.errorDescription

        // THEN
        XCTAssertNotNil(description)
        XCTAssertTrue(description?.contains("Network error") ?? false, "Should contain network error message")
        XCTAssertTrue(description?.contains("No internet connection") ?? false, "Should contain underlying error description")
    }

    func testLocalizedError_Conformance() {
        // GIVEN
        let error = NetworkError.invalidURL as Error

        // WHEN
        let localizedDescription = error.localizedDescription

        // THEN
        XCTAssertEqual(localizedDescription, "Invalid URL", "Should conform to LocalizedError protocol")
    }
}
