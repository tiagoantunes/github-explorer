//
//  LoadingFooterView.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Footer view for collection view showing loading or error state during pagination
final class LoadingFooterView: UICollectionReusableView {
    static let reuseIdentifier = "LoadingFooterView"

    // MARK: - UI Components

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Retry", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        return button
    }()

    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        return stack
    }()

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
        self.addSubview(self.containerStack)

        self.containerStack.addArrangedSubview(self.activityIndicator)
        self.containerStack.addArrangedSubview(self.errorLabel)
        self.containerStack.addArrangedSubview(self.retryButton)

        self.retryButton.addTarget(self, action: #selector(handleRetryTap), for: .touchUpInside)

        NSLayoutConstraint.activate([
            self.containerStack.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            self.containerStack.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            self.containerStack.leadingAnchor.constraint(greaterThanOrEqualTo: self.leadingAnchor, constant: 20),
            self.containerStack.trailingAnchor.constraint(lessThanOrEqualTo: self.trailingAnchor, constant: -20),
            self.containerStack.topAnchor.constraint(greaterThanOrEqualTo: self.topAnchor, constant: 12),
            self.containerStack.bottomAnchor.constraint(lessThanOrEqualTo: self.bottomAnchor, constant: -12),

            self.errorLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 300)
        ])
    }

    // MARK: - Configuration

    func configure(isLoading: Bool, error: String?) {
        if isLoading {
            // Show loading state
            self.activityIndicator.startAnimating()
            self.activityIndicator.isHidden = false
            self.errorLabel.isHidden = true
            self.retryButton.isHidden = true
        } else if let error = error {
            // Show error state with retry
            self.activityIndicator.stopAnimating()
            self.activityIndicator.isHidden = true
            self.errorLabel.isHidden = false
            self.errorLabel.text = error
            self.retryButton.isHidden = false
        } else {
            // Hide everything
            self.activityIndicator.stopAnimating()
            self.activityIndicator.isHidden = true
            self.errorLabel.isHidden = true
            self.retryButton.isHidden = true
        }
    }

    // MARK: - Actions

    @objc private func handleRetryTap() {
        self.onRetry?()
    }

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        self.activityIndicator.stopAnimating()
        self.onRetry = nil
    }
}
