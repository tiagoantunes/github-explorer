//
//  APIEndpoint.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Represents query parameters for API requests
struct APIQueryParameters {
    private var parameters: [String: String] = [:]

    mutating func add(_ key: String, value: String) {
        self.parameters[key] = value
    }

    mutating func add(_ key: String, value: Int) {
        self.parameters[key] = String(value)
    }

    var queryItems: [URLQueryItem] {
        return self.parameters.map { URLQueryItem(name: $0.key, value: $0.value) }
    }
}

/// Github API endpoints with clean separation of path and parameters
enum APIEndpoint {
    case publicRepositories(since: Int)
    case searchRepositories(query: String, parameters: SearchParameters)
    case repositoryDetails(owner: String, repo: String)

    /// Search parameters for repository search
    struct SearchParameters {
        let sort: String
        let perPage: Int
        let page: Int

        init(sort: String = "stars", perPage: Int = 30, page: Int = 1) {
            self.sort = sort
            self.perPage = perPage
            self.page = page
        }
    }

    // MARK: - Base URL

    private static let baseURL = "https://api.github.com"

    // MARK: - Path

    private var path: String {
        switch self {
        case .publicRepositories:
            return "/repositories"
        case .searchRepositories:
            return "/search/repositories"
        case .repositoryDetails(let owner, let repo):
            return "/repos/\(owner)/\(repo)"
        }
    }

    // MARK: - Query Parameters

    private var queryParameters: APIQueryParameters {
        var params = APIQueryParameters()

        switch self {
        case .publicRepositories(let since):
            params.add("since", value: since)

        case .searchRepositories(let query, let parameters):
            params.add("q", value: query)
            params.add("sort", value: parameters.sort)
            params.add("per_page", value: parameters.perPage)
            params.add("page", value: parameters.page)

        case .repositoryDetails:
            break // No query parameters
        }

        return params
    }

    // MARK: - URL Construction

    var url: URL? {
        var components = URLComponents(string: Self.baseURL + self.path)

        let queryItems = self.queryParameters.queryItems
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }

        return components?.url
    }
}

// MARK: - Convenience Initializers

extension APIEndpoint {
    /// Creates a search endpoint for repositories by language
    static func searchByLanguage(_ language: String, sort: String = "stars", perPage: Int = 30, page: Int = 1) -> APIEndpoint {
        let query = "language:\(language)"
        let parameters = SearchParameters(sort: sort, perPage: perPage, page: page)
        return .searchRepositories(query: query, parameters: parameters)
    }

    /// Creates a search endpoint for popular repositories (stars > 1000)
    static func popularRepositories(sort: String = "stars", perPage: Int = 30, page: Int = 1) -> APIEndpoint {
        let query = "stars:>1000"
        let parameters = SearchParameters(sort: sort, perPage: perPage, page: page)
        return .searchRepositories(query: query, parameters: parameters)
    }
}
