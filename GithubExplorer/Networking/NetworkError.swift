//
//  NetworkError.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Network-related errors that can occur during API requests
enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case rateLimitExceeded(resetTime: Date)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .rateLimitExceeded(let resetTime):
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return "Rate limit exceeded. Try again after \(formatter.string(from: resetTime))"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
