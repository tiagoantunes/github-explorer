//
//  StatisticsSectionView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import SwiftUI

/// View displaying repository statistics (stars and forks)
struct StatisticsSectionView: View {
    let title: String
    let stargazersCount: Int
    let forksCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            HStack(spacing: 24) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("\(stargazersCount)")
                        .font(.body)
                }

                HStack(spacing: 4) {
                    Image(systemName: "tuningfork")
                        .foregroundColor(.gray)
                    Text("\(forksCount)")
                        .font(.body)
                }
            }
        }
    }
}
