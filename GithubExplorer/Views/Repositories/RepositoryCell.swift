//
//  RepositoryCell.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 19/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Custom collection view cell for displaying repository information
final class RepositoryCell: UICollectionViewCell {
    static let reuseIdentifier = "RepositoryCell"

    // MARK: - UI Components

    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()

    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .systemGray5
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.numberOfLines = 2
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 3
        return label
    }()

    private let starsLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    private var imageLoadTask: Task<Void, Never>?

    // MARK: - Transition Support

    /// Returns the avatar's frame in window coordinates for transition animations
    var avatarFrame: CGRect {
        return self.avatarImageView.convert(self.avatarImageView.bounds, to: nil)
    }

    /// Returns the current avatar image for transition animations
    var avatarImage: UIImage? {
        return self.avatarImageView.image
    }

    /// Sets the avatar visibility for transition animations
    /// - Parameter hidden: True to hide the avatar, false to show it
    func setAvatarHidden(_ hidden: Bool) {
        self.avatarImageView.alpha = hidden ? 0 : 1
    }

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupViews() {
        self.contentView.addSubview(self.containerView)
        self.containerView.addSubview(self.avatarImageView)
        self.containerView.addSubview(self.nameLabel)
        self.containerView.addSubview(self.descriptionLabel)
        self.containerView.addSubview(self.starsLabel)

        NSLayoutConstraint.activate([
            // Container view
            self.containerView.topAnchor.constraint(equalTo: self.contentView.topAnchor),
            self.containerView.leadingAnchor.constraint(equalTo: self.contentView.leadingAnchor),
            self.containerView.trailingAnchor.constraint(equalTo: self.contentView.trailingAnchor),
            self.containerView.bottomAnchor.constraint(equalTo: self.contentView.bottomAnchor),

            // Avatar image
            self.avatarImageView.topAnchor.constraint(equalTo: self.containerView.topAnchor, constant: 12),
            self.avatarImageView.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 12),
            self.avatarImageView.widthAnchor.constraint(equalToConstant: 40),
            self.avatarImageView.heightAnchor.constraint(equalToConstant: 40),

            // Name label - centered vertically with avatar
            self.nameLabel.centerYAnchor.constraint(equalTo: self.avatarImageView.centerYAnchor),
            self.nameLabel.leadingAnchor.constraint(equalTo: self.avatarImageView.trailingAnchor, constant: 8),
            self.nameLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -12),

            // Description label
            self.descriptionLabel.topAnchor.constraint(equalTo: self.avatarImageView.bottomAnchor, constant: 8),
            self.descriptionLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 12),
            self.descriptionLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -12),

            // Stars label
            self.starsLabel.topAnchor.constraint(equalTo: self.descriptionLabel.bottomAnchor, constant: 8),
            self.starsLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 12),
            self.starsLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -12),
            self.starsLabel.bottomAnchor.constraint(equalTo: self.containerView.bottomAnchor, constant: -12)
        ])
    }

    // MARK: - Configuration

    func configure(with repository: Repository) {
        self.nameLabel.text = repository.name
        self.descriptionLabel.text = repository.description ?? "No description available"
        self.starsLabel.text = "⭐ \(self.formatNumber(repository.stargazersCount))"

        // Load avatar image asynchronously
        self.loadImage(from: repository.owner.avatarUrl)
    }

    // MARK: - Image Loading

    private func loadImage(from urlString: String) {
        // Cancel previous task
        self.imageLoadTask?.cancel()

        // Reset image
        self.avatarImageView.image = nil

        guard let url = URL(string: urlString) else { return }

        self.imageLoadTask = Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)

                guard !Task.isCancelled else { return }

                if let image = UIImage(data: data) {
                    await MainActor.run {
                        self.avatarImageView.image = image
                    }
                }
            } catch {
                // Silent fail for image loading
            }
        }
    }

    // MARK: - Helpers

    private func formatNumber(_ number: Int) -> String {
        if number >= 1000 {
            let thousands = Double(number) / 1000.0
            return String(format: "%.1fk", thousands)
        }
        return "\(number)"
    }

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        self.imageLoadTask?.cancel()
        self.avatarImageView.image = nil
        self.avatarImageView.alpha = 1 // Reset alpha in case cell was hidden during transition
        self.nameLabel.text = nil
        self.descriptionLabel.text = nil
        self.starsLabel.text = nil
    }
}
