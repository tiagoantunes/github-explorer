//
//  Logger.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation
import os.log

/// Centralized logging utility for debugging and monitoring
enum Logger {
    private static let subsystem = "com.github.explorer"

    static let network = OSLog(subsystem: subsystem, category: "Network")
    static let viewModel = OSLog(subsystem: subsystem, category: "ViewModel")
    static let ui = OSLog(subsystem: subsystem, category: "UI")
    static let cache = OSLog(subsystem: subsystem, category: "Cache")

    /// Log a debug message
    static func debug(_ message: String, log: OSLog = .default, function: String = #function, file: String = #file, line: Int = #line) {
        #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        os_log(.debug, log: log, "[%{public}@:%d %{public}@] %{public}@", fileName, line, function, message)
        #endif
    }

    /// Log an info message
    static func info(_ message: String, log: OSLog = .default) {
        os_log(.info, log: log, "%{public}@", message)
    }

    /// Log an error message
    static func error(_ message: String, error: Error? = nil, log: OSLog = .default) {
        if let error = error {
            os_log(.error, log: log, "%{public}@: %{public}@", message, error.localizedDescription)
        } else {
            os_log(.error, log: log, "%{public}@", message)
        }
    }

    /// Log a warning message
    static func warning(_ message: String, log: OSLog = .default) {
        os_log(.default, log: log, "⚠️ %{public}@", message)
    }
}
