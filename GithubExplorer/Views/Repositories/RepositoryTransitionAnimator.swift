//
//  RepositoryTransitionAnimator.swift
//  GithubExplorer
//
//  Created by Tiago Antunes on 20/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import UIKit

/// Custom transition animator for shared element animation between repository list and detail
final class RepositoryTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {

    // MARK: - Constants

    private enum Constants {
        static let cellAvatarSize: CGFloat = 40
        static let cellAvatarCornerRadius: CGFloat = 20
        static let detailAvatarSize: CGFloat = 80
        static let detailAvatarCornerRadius: CGFloat = 40
        static let horizontalPadding: CGFloat = 16
        static let vStackPadding: CGFloat = 16
        static let swiftUISpacing: CGFloat = 16
        static let inlineNavBarHeight: CGFloat = 44
    }

    // MARK: - Properties

    private let duration: TimeInterval = 0.4
    private let isPresenting: Bool
    private var selectedCell: RepositoryCell?
    private var avatarVisibility: AvatarVisibility?

    init(isPresenting: Bool, selectedCell: RepositoryCell? = nil, avatarVisibility: AvatarVisibility? = nil) {
        self.isPresenting = isPresenting
        self.selectedCell = selectedCell
        self.avatarVisibility = avatarVisibility
        super.init()
    }

    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return self.duration
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        if self.isPresenting {
            self.animatePresentation(using: transitionContext)
        } else {
            self.animateDismissal(using: transitionContext)
        }
    }

    private func animatePresentation(using transitionContext: UIViewControllerContextTransitioning) {
        guard let toViewController = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }

        let containerView = transitionContext.containerView
        let finalFrame = transitionContext.finalFrame(for: toViewController)

        // Setup destination view
        toViewController.view.frame = finalFrame
        toViewController.view.alpha = 0

        // Hide the detail screen avatar during transition
        self.avatarVisibility?.isVisible = false

        // Force layout pass before animation to prevent post-transition jumps
        toViewController.view.setNeedsLayout()
        toViewController.view.layoutIfNeeded()

        containerView.addSubview(toViewController.view)

        // Create animated image view if we have a selected cell
        var animatedImageView: UIImageView?
        if let cell = self.selectedCell,
           let image = cell.avatarImage {

            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 20
            imageView.frame = cell.avatarFrame
            containerView.addSubview(imageView)
            animatedImageView = imageView

            // Hide only the cell's avatar image during transition
            cell.setAvatarHidden(true)
        }

        // Animate
        UIView.animate(
            withDuration: self.duration,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0,
            options: [.curveEaseInOut],
            animations: {
                toViewController.view.alpha = 1

                // Animate the image to detail screen position
                if let imageView = animatedImageView {
                    let detailImageSize: CGFloat = 80
                    let detailImageX: CGFloat = 16

                    // Calculate using the FINAL navigation bar height (inline mode)
                    // During transition, nav bar animates from large to inline
                    // We need to position based on where it will END UP, not where it is now
                    let statusBarHeight = toViewController.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
                    let inlineNavBarHeight: CGFloat = 44 // Standard inline nav bar height
                    let finalNavBarBottom = statusBarHeight + inlineNavBarHeight
                    let vStackPadding: CGFloat = 16
                    // Account for SwiftUI ScrollView internal spacing
                    let swiftUISpacing: CGFloat = 16
                    let detailImageY = finalNavBarBottom + vStackPadding + swiftUISpacing

                    imageView.frame = CGRect(
                        x: detailImageX,
                        y: detailImageY,
                        width: detailImageSize,
                        height: detailImageSize
                    )

                    // Change to circle shape to match detail screen
                    imageView.layer.cornerRadius = 40
                }
            },
            completion: { finished in
                // Remove animated image and show real avatars immediately
                animatedImageView?.removeFromSuperview()
                self.selectedCell?.setAvatarHidden(false)
                self.selectedCell = nil

                // Show the detail avatar again
                self.avatarVisibility?.isVisible = true

                // Complete transition
                transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
            }
        )
    }

    private func animateDismissal(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromViewController = transitionContext.viewController(forKey: .from),
              let toViewController = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }

        let containerView = transitionContext.containerView
        let finalFrame = transitionContext.finalFrame(for: toViewController)

        // Setup the destination view controller
        toViewController.view.frame = finalFrame
        containerView.insertSubview(toViewController.view, belowSubview: fromViewController.view)

        // Hide the detail screen avatar during transition
        self.avatarVisibility?.isVisible = false

        // Create animated image view if we have a target cell
        var animatedImageView: UIImageView?
        if let cell = self.selectedCell,
           let image = cell.avatarImage {

            // Calculate current position of avatar in detail screen
            let statusBarHeight = fromViewController.view.window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
            let inlineNavBarHeight: CGFloat = 44
            let finalNavBarBottom = statusBarHeight + inlineNavBarHeight
            let vStackPadding: CGFloat = 16
            let swiftUISpacing: CGFloat = 16
            let startY = finalNavBarBottom + vStackPadding + swiftUISpacing

            let imageView = UIImageView(image: image)
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 40 // Start as circle
            imageView.frame = CGRect(x: 16, y: startY, width: 80, height: 80)
            containerView.addSubview(imageView)
            animatedImageView = imageView

            // Hide only the cell's avatar during transition
            cell.setAvatarHidden(true)
        }

        // Animate
        UIView.animate(
            withDuration: self.duration,
            delay: 0,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0,
            options: [.curveEaseInOut],
            animations: {
                fromViewController.view.alpha = 0

                // Animate image back to cell position
                if let imageView = animatedImageView, let cell = self.selectedCell {
                    imageView.frame = cell.avatarFrame
                    imageView.layer.cornerRadius = 20 // Back to rounded square
                }
            },
            completion: { finished in
                // Clean up
                animatedImageView?.removeFromSuperview()
                self.selectedCell?.setAvatarHidden(false)
                self.selectedCell = nil

                // Show the detail avatar again (in case transition was cancelled)
                self.avatarVisibility?.isVisible = true

                if !transitionContext.transitionWasCancelled {
                    fromViewController.view.removeFromSuperview()
                }
                fromViewController.view.alpha = 1 // Reset alpha for future transitions
                transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
            }
        )
    }
}
