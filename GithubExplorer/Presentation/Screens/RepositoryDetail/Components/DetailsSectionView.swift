//
//  DetailsSectionView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import SwiftUI

/// View displaying repository details (language and last updated)
struct DetailsSectionView: View {
    let title: String
    let language: String?
    let lastUpdated: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            VStack(alignment: .leading, spacing: 4) {
                if let language = language {
                    Text("Language: \(language)")
                        .font(.body)
                }

                Text("Last updated: \(lastUpdated)")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}
