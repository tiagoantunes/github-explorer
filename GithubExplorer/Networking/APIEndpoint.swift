//
//  APIEndpoint.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Github API endpoints
enum APIEndpoint {
    case publicRepositories(since: Int)
    case searchRepositories(language: String, sort: String, perPage: Int, page: Int)
    case repositoryDetails(owner: String, repo: String)

    var url: URL? {
        let baseURL = "https://api.github.com"
        let path: String

        switch self {
        case .publicRepositories(let since):
            path = "/repositories?since=\(since)"
        case .searchRepositories(let language, let sort, let perPage, let page):
            // Support both language search and general queries (like "stars:>1000")
            let query: String
            if language.contains(":") {
                // Already a query string (e.g., "stars:>1000")
                query = language
            } else {
                // Language search
                query = "language:\(language)"
            }

            guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
                return nil
            }
            path = "/search/repositories?q=\(encodedQuery)&sort=\(sort)&per_page=\(perPage)&page=\(page)"
        case .repositoryDetails(let owner, let repo):
            path = "/repos/\(owner)/\(repo)"
        }

        return URL(string: baseURL + path)
    }
}
