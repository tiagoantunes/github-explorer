//
//  OwnerHeaderView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import SwiftUI

/// View displaying repository owner information with avatar
struct OwnerHeaderView: View {
    let owner: Owner
    let repositoryFullName: String
    let avatarVisibility: AvatarVisibility

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: owner.avatarUrl)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 80, height: 80)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .clipShape(Circle())
                case .failure:
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            .opacity(avatarVisibility.isVisible ? 1 : 0)

            VStack(alignment: .leading, spacing: 4) {
                Text(owner.login)
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(repositoryFullName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}
