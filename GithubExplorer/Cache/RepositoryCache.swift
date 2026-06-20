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
    func save(_ repositories: [Repository], sortBy: SortOption) throws
    func load(sortBy: SortOption) throws -> [Repository]?
    func clear()
    func isCacheValid(sortBy: SortOption) -> Bool
}

/// Cache implementation using UserDefaults with 1-hour expiry
/// Supports separate caches for each sort option (stars, forks, updated)
final class RepositoryCache: RepositoryCacheProtocol {
    private let cacheExpiry: TimeInterval = 3600 // 1 hour
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    private func cacheKey(for sortBy: SortOption) -> String {
        return "cached_repositories_\(sortBy.rawValue)"
    }

    private func timestampKey(for sortBy: SortOption) -> String {
        return "cache_timestamp_\(sortBy.rawValue)"
    }

    func save(_ repositories: [Repository], sortBy: SortOption) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(repositories)

        self.userDefaults.set(data, forKey: self.cacheKey(for: sortBy))
        self.userDefaults.set(Date(), forKey: self.timestampKey(for: sortBy))
    }

    func load(sortBy: SortOption) throws -> [Repository]? {
        guard self.isCacheValid(sortBy: sortBy) else {
            return nil
        }

        guard let data = self.userDefaults.data(forKey: self.cacheKey(for: sortBy)) else {
            return nil
        }

        let decoder = JSONDecoder()
        return try decoder.decode([Repository].self, from: data)
    }

    func clear() {
        // Clear all sort caches
        for sortOption in SortOption.allCases {
            self.userDefaults.removeObject(forKey: self.cacheKey(for: sortOption))
            self.userDefaults.removeObject(forKey: self.timestampKey(for: sortOption))
        }
    }

    func isCacheValid(sortBy: SortOption) -> Bool {
        guard let timestamp = self.userDefaults.object(forKey: self.timestampKey(for: sortBy)) as? Date else {
            return false
        }

        let now = Date()
        let elapsed = now.timeIntervalSince(timestamp)
        return elapsed < self.cacheExpiry
    }
}
