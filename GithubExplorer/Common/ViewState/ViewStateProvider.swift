//
//  ViewStateProvider.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 23/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import Foundation

/// Protocol for ViewModels that provide view state
protocol ViewStateProvider {
    associatedtype Content
    var viewState: ViewState<Content> { get }
}
