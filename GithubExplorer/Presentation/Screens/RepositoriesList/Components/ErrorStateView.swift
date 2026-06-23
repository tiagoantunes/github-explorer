//
//  ErrorStateView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 21/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Reusable error state view with retry button
final class ErrorStateView: UIView {

    // MARK: - UI Components

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .systemOrange
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title2)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let retryButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Try Again"
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24)
        config.cornerStyle = .medium

        let button = UIButton(configuration: config)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel, messageLabel, retryButton])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        stack.setCustomSpacing(24, after: messageLabel)
        return stack
    }()

    // MARK: - Properties

    var onRetry: (() -> Void)?

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        self.backgroundColor = .systemBackground
        self.addSubview(stackView)

        retryButton.addTarget(self, action: #selector(handleRetryTap), for: .touchUpInside)

        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),

            messageLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 300),

            stackView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: self.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: self.trailingAnchor, constant: -20)
        ])
    }

    // MARK: - Actions

    @objc private func handleRetryTap() {
        self.onRetry?()
    }

    // MARK: - Configuration

    /// Configures the error state view with content
    /// - Parameters:
    ///   - title: Title text
    ///   - message: Message text
    ///   - iconName: SF Symbol name for the icon
    func configure(title: String, message: String, iconName: String) {
        self.titleLabel.text = title
        self.messageLabel.text = message
        self.imageView.image = UIImage(systemName: iconName)
    }
}
