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
    func fetchPublicRepositories(since: Int, sortBy: String) async throws -> [Repository]
    func searchRepositories(language: String, page: Int, sortBy: String) async throws -> [Repository]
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
    /// - Parameters:
    ///   - since: The ID of the last repository seen (for pagination)
    ///   - sortBy: Sort criteria (stars, forks, updated)
    /// - Returns: Array of repositories
    func fetchPublicRepositories(since: Int = 0, sortBy: String = "stars") async throws -> [Repository] {
        Logger.debug("Fetching public repositories with since=\(since), sortBy=\(sortBy)", log: Logger.network)

        // Use search API to get repositories with complete data
        // Since parameter is not used with search API, using page 1
        guard let url = APIEndpoint.searchRepositories(
            language: "stars:>1000",
            sort: sortBy,
            perPage: 30,
            page: 1
        ).url else {
            Logger.error("Invalid URL for fetchPublicRepositories", log: Logger.network)
            throw NetworkError.invalidURL
        }

        let responseDTO: SearchResponseDTO = try await performRequest(url: url)
        let response = SearchResponseMapper.toDomain(responseDTO)
        Logger.info("Fetched \(response.items.count) public repositories with sortBy=\(sortBy)", log: Logger.network)
        return response.items
    }

    /// Searches repositories by programming language
    /// - Parameters:
    ///   - language: The programming language to filter by (e.g., "Swift", "Rust")
    ///   - page: The page number for pagination (default: 1)
    ///   - sortBy: Sort criteria (stars, forks, updated)
    /// - Returns: Array of repositories matching the language
    func searchRepositories(language: String, page: Int = 1, sortBy: String = "stars") async throws -> [Repository] {
        Logger.debug("Searching repositories: language='\(language)', page=\(page), sortBy=\(sortBy)", log: Logger.network)

        guard let url = APIEndpoint.searchRepositories(
            language: language,
            sort: sortBy,
            perPage: 30,
            page: page
        ).url else {
            Logger.error("Invalid URL for searchRepositories with language='\(language)'", log: Logger.network)
            throw NetworkError.invalidURL
        }

        let responseDTO: SearchResponseDTO = try await performRequest(url: url)
        let response = SearchResponseMapper.toDomain(responseDTO)
        Logger.info("Search returned \(response.items.count) repositories for language='\(language)' page=\(page) sortBy=\(sortBy)", log: Logger.network)
        return response.items
    }

    // MARK: - Private Methods

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        Logger.debug("Performing request: \(url.absoluteString)", log: Logger.network)

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                Logger.error("Invalid HTTP response for URL: \(url.absoluteString)", log: Logger.network)
                throw NetworkError.invalidResponse
            }

            Logger.debug("Received response: status=\(httpResponse.statusCode), size=\(data.count) bytes", log: Logger.network)

            // Check for rate limiting
            if httpResponse.statusCode == 403,
               let resetTimeString = httpResponse.value(forHTTPHeaderField: "X-RateLimit-Reset"),
               let resetTimeInterval = TimeInterval(resetTimeString) {
                let resetDate = Date(timeIntervalSince1970: resetTimeInterval)
                Logger.warning("Rate limit exceeded. Reset time: \(resetDate)", log: Logger.network)
                throw NetworkError.rateLimitExceeded(resetTime: resetDate)
            }

            // Handle 422 as empty results (invalid search query like unknown language)
            // This is not an error - it's a valid response indicating no matches
            if httpResponse.statusCode == 422 {
                Logger.info("Search validation failed (HTTP 422), returning empty results", log: Logger.network)
                // Return empty SearchResponseDTO for search endpoints
                if let emptyResponse = SearchResponseDTO(totalCount: 0, incompleteResults: false, items: []) as? T {
                    return emptyResponse
                }
                // For other types, this is unexpected, so throw
                Logger.error("Unexpected HTTP 422 for non-search endpoint", log: Logger.network)
                throw NetworkError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                Logger.error("HTTP error: status=\(httpResponse.statusCode) for URL: \(url.absoluteString)", log: Logger.network)
                throw NetworkError.invalidResponse
            }

            do {
                return try self.decoder.decode(T.self, from: data)
            } catch {
                Logger.error("Failed to decode response", error: error, log: Logger.network)
                throw NetworkError.decodingError(error)
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            Logger.error("Network request failed for URL: \(url.absoluteString)", error: error, log: Logger.network)
            throw NetworkError.networkError(error)
        }
    }
}
