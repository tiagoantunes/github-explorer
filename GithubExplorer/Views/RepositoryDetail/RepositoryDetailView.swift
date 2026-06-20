//
//  RepositoryDetailView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import SwiftUI

/// SwiftUI view displaying detailed information about a repository
struct RepositoryDetailView: View {
    @State var viewModel: RepositoryDetailViewModel
    var avatarVisibility: AvatarVisibility

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Owner Section
                HStack(spacing: 16) {
                    AsyncImage(url: URL(string: self.viewModel.repository.owner.avatarUrl)) { phase in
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
                        Text(self.viewModel.repository.owner.login)
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text(self.viewModel.repository.fullName)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }

                Divider()

                // Description Section
                if let description = self.viewModel.repository.description, !description.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)

                        Text(description)
                            .font(.body)
                            .foregroundColor(.primary)
                    }

                    Divider()
                }

                // Statistics Section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Statistics")
                        .font(.headline)

                    HStack(spacing: 32) {
                        StatisticView(
                            icon: "star.fill",
                            title: "Stars",
                            value: self.viewModel.formattedStars,
                            color: .yellow
                        )

                        StatisticView(
                            icon: "tuningfork",
                            title: "Forks",
                            value: self.viewModel.formattedForks,
                            color: .blue
                        )

                        Spacer()
                    }
                }

                Divider()

                // Details Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Details")
                        .font(.headline)

                    DetailRowView(
                        icon: "chevron.left.forwardslash.chevron.right",
                        title: "Language",
                        value: self.viewModel.languageDisplay
                    )

                    DetailRowView(
                        icon: "clock.fill",
                        title: "Last Updated",
                        value: self.viewModel.formattedDate
                    )
                }

                Divider()

                // Link Section
                if let url = URL(string: self.viewModel.repository.htmlUrl) {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "arrow.up.right.square.fill")
                            Text("View on GitHub")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .font(.body)
                        .foregroundColor(.blue)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                    }
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle(self.viewModel.repository.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Supporting Views

struct StatisticView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: self.icon)
                    .foregroundColor(self.color)
                Text(self.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Text(self.value)
                .font(.title3)
                .fontWeight(.semibold)
        }
    }
}

struct DetailRowView: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: self.icon)
                .foregroundColor(.secondary)
                .frame(width: 24)

            Text(self.title)
                .foregroundColor(.secondary)

            Spacer()

            Text(self.value)
                .fontWeight(.medium)
        }
        .font(.body)
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        RepositoryDetailView(
            viewModel: RepositoryDetailViewModel(
                repository: Repository(
                    id: 1,
                    name: "swift",
                    fullName: "apple/swift",
                    description: "The Swift Programming Language",
                    owner: Owner(
                        id: 1,
                        login: "apple",
                        avatarUrl: "https://avatars.githubusercontent.com/u/10639145"
                    ),
                    stargazersCount: 67000,
                    forksCount: 10000,
                    language: "Swift",
                    updatedAt: "2026-06-20T12:00:00Z",
                    htmlUrl: "https://github.com/apple/swift"
                )
            ),
            avatarVisibility: AvatarVisibility()
        )
    }
}
