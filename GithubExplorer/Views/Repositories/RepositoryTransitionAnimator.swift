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

    private let duration: TimeInterval = 0.3
    private let isPresenting: Bool

    init(isPresenting: Bool) {
        self.isPresenting = isPresenting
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

        // Setup initial state
        toViewController.view.frame = finalFrame
        toViewController.view.alpha = 0

        containerView.addSubview(toViewController.view)

        // Animate
        UIView.animate(
            withDuration: self.duration,
            delay: 0,
            options: [.curveEaseInOut],
            animations: {
                toViewController.view.alpha = 1
            },
            completion: { finished in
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

        // Animate
        UIView.animate(
            withDuration: self.duration,
            delay: 0,
            options: [.curveEaseInOut],
            animations: {
                fromViewController.view.alpha = 0
            },
            completion: { finished in
                // Clean up
                if !transitionContext.transitionWasCancelled {
                    fromViewController.view.removeFromSuperview()
                }
                fromViewController.view.alpha = 1 // Reset alpha for future transitions
                transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
            }
        )
    }
}
