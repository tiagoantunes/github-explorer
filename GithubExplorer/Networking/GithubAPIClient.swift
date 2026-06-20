//
//  GithubAPIClient.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol for Github API client operations
protocol GithubAPIClientProtocol {
    func fetchPublicRepositories(since: Int) async throws -> [Repository]
    func searchRepositories(language: String, page: Int) async throws -> [Repository]
}

/// Github API client using URLSession with async/await
actor GithubAPIClient: GithubAPIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }

    /// Fetches public repositories from Github
    /// Note: Uses search API with stars filter since /repositories endpoint lacks needed fields
    /// - Parameter since: The ID of the last repository seen (for pagination)
    /// - Returns: Array of repositories
    func fetchPublicRepositories(since: Int = 0) async throws -> [Repository] {
        // Use search API to get repositories with complete data
        // Since parameter is not used with search API, using page 1
        guard let url = APIEndpoint.searchRepositories(
            language: "stars:>1000",
            sort: "stars",
            perPage: 30,
            page: 1
        ).url else {
            throw NetworkError.invalidURL
        }

        let response: SearchResponse = try await performRequest(url: url)
        return response.items
    }

    /// Searches repositories by programming language
    /// - Parameters:
    ///   - language: The programming language to filter by (e.g., "Swift", "Rust")
    ///   - page: The page number for pagination (default: 1)
    /// - Returns: Array of repositories matching the language
    func searchRepositories(language: String, page: Int = 1) async throws -> [Repository] {
        guard let url = APIEndpoint.searchRepositories(
            language: language,
            sort: "stars",
            perPage: 30,
            page: page
        ).url else {
            throw NetworkError.invalidURL
        }

        let response: SearchResponse = try await performRequest(url: url)
        return response.items
    }

    // MARK: - Private Methods

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            // Check for rate limiting
            if httpResponse.statusCode == 403,
               let resetTimeString = httpResponse.value(forHTTPHeaderField: "X-RateLimit-Reset"),
               let resetTimeInterval = TimeInterval(resetTimeString) {
                let resetDate = Date(timeIntervalSince1970: resetTimeInterval)
                throw NetworkError.rateLimitExceeded(resetTime: resetDate)
            }

            guard httpResponse.statusCode == 200 else {
                throw NetworkError.invalidResponse
            }

            do {
                return try self.decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError(error)
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.networkError(error)
        }
    }
}
