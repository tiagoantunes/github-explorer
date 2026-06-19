//
//  RepositoryCache.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

// Repository model needs to be accessible for caching
// This is defined in Models/Repository.swift

/// Protocol for repository caching operations
protocol RepositoryCacheProtocol {
    func save(_ repositories: [Repository]) throws
    func load() throws -> [Repository]?
    func clear()
    func isCacheValid() -> Bool
}

/// Cache implementation using UserDefaults with 1-hour expiry
final class RepositoryCache: RepositoryCacheProtocol {
    private let cacheKey = "cached_repositories"
    private let timestampKey = "cache_timestamp"
    private let cacheExpiry: TimeInterval = 3600 // 1 hour

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func save(_ repositories: [Repository]) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(repositories)

        self.userDefaults.set(data, forKey: self.cacheKey)
        self.userDefaults.set(Date(), forKey: self.timestampKey)
    }

    func load() throws -> [Repository]? {
        guard self.isCacheValid() else {
            return nil
        }

        guard let data = self.userDefaults.data(forKey: self.cacheKey) else {
            return nil
        }

        let decoder = JSONDecoder()
        return try decoder.decode([Repository].self, from: data)
    }

    func clear() {
        self.userDefaults.removeObject(forKey: self.cacheKey)
        self.userDefaults.removeObject(forKey: self.timestampKey)
    }

    func isCacheValid() -> Bool {
        guard let timestamp = self.userDefaults.object(forKey: self.timestampKey) as? Date else {
            return false
        }

        let now = Date()
        let elapsed = now.timeIntervalSince(timestamp)
        return elapsed < self.cacheExpiry
    }
}
