//
//  LoadingFooterViewTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 22/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class LoadingFooterViewTests: XCTestCase {

    var sut: LoadingFooterView!

    override func setUp() {
        super.setUp()
        self.sut = LoadingFooterView(frame: CGRect(x: 0, y: 0, width: 375, height: 50))
    }

    override func tearDown() {
        self.sut = nil
        super.tearDown()
    }

    // MARK: - Configuration Tests

    func testConfigure_IdleState_HidesAllElements() {
        // GIVEN - Footer view

        // WHEN - Configure with idle state
        self.sut.configure(isLoading: false, error: nil)

        // THEN - All elements should be hidden
        XCTAssertFalse(self.sut.activityIndicator.isAnimating, "Spinner should not be animating in idle state")
        XCTAssertTrue(self.sut.errorLabel.isHidden, "Error label should be hidden in idle state")
        XCTAssertTrue(self.sut.retryButton.isHidden, "Retry button should be hidden in idle state")
    }

    func testConfigure_LoadingState_ShowsSpinner() {
        // GIVEN - Footer view

        // WHEN - Configure with loading state
        self.sut.configure(isLoading: true, error: nil)

        // THEN - Spinner should be visible and animating
        XCTAssertTrue(self.sut.activityIndicator.isAnimating, "Spinner should be animating in loading state")
        XCTAssertTrue(self.sut.errorLabel.isHidden, "Error label should be hidden in loading state")
        XCTAssertTrue(self.sut.retryButton.isHidden, "Retry button should be hidden in loading state")
    }

    func testConfigure_ErrorState_ShowsErrorAndRetryButton() {
        // GIVEN - Footer view and error message
        let errorMessage = "Network error occurred"

        // WHEN - Configure with error state
        self.sut.configure(isLoading: false, error: errorMessage)

        // THEN - Error label and retry button should be visible
        XCTAssertFalse(self.sut.activityIndicator.isAnimating, "Spinner should not be animating in error state")
        XCTAssertFalse(self.sut.errorLabel.isHidden, "Error label should be visible in error state")
        XCTAssertEqual(self.sut.errorLabel.text, errorMessage, "Error label should display the error message")
        XCTAssertFalse(self.sut.retryButton.isHidden, "Retry button should be visible in error state")
    }

    func testConfigure_ErrorState_LongMessage_DisplaysCorrectly() {
        // GIVEN - Footer view and long error message
        let longErrorMessage = "This is a very long error message that should still be displayed correctly in the footer view without any truncation issues"

        // WHEN - Configure with long error message
        self.sut.configure(isLoading: false, error: longErrorMessage)

        // THEN - Error message should be set (UI will handle truncation/wrapping)
        XCTAssertEqual(self.sut.errorLabel.text, longErrorMessage, "Long error message should be set")
        XCTAssertFalse(self.sut.errorLabel.isHidden, "Error label should be visible")
    }

    // MARK: - Retry Button Tests

    func testRetryButton_TriggersCallback() {
        // GIVEN - Footer view configured with error
        var retryWasCalled = false
        self.sut.onRetry = {
            retryWasCalled = true
        }
        self.sut.configure(isLoading: false, error: "Error")

        // WHEN - Tap retry button
        self.sut.retryButton.sendActions(for: .touchUpInside)

        // THEN - Callback should be triggered
        XCTAssertTrue(retryWasCalled, "Retry callback should be triggered when button is tapped")
    }

    func testRetryButton_WithoutCallback_DoesNotCrash() {
        // GIVEN - Footer view configured with error but no callback
        self.sut.onRetry = nil
        self.sut.configure(isLoading: false, error: "Error")

        // WHEN - Tap retry button
        // THEN - Should not crash
        XCTAssertNoThrow(self.sut.retryButton.sendActions(for: .touchUpInside), "Should not crash without callback")
    }

    // MARK: - State Transition Tests

    func testStateTransition_LoadingToError() {
        // GIVEN - Footer in loading state
        self.sut.configure(isLoading: true, error: nil)
        XCTAssertTrue(self.sut.activityIndicator.isAnimating, "Should start in loading state")

        // WHEN - Transition to error state
        self.sut.configure(isLoading: false, error: "Error occurred")

        // THEN - Should show error state
        XCTAssertFalse(self.sut.activityIndicator.isAnimating, "Spinner should stop")
        XCTAssertFalse(self.sut.errorLabel.isHidden, "Error label should appear")
        XCTAssertFalse(self.sut.retryButton.isHidden, "Retry button should appear")
    }

    func testStateTransition_ErrorToLoading() {
        // GIVEN - Footer in error state
        self.sut.configure(isLoading: false, error: "Error")
        XCTAssertFalse(self.sut.errorLabel.isHidden, "Should start in error state")

        // WHEN - Transition to loading state
        self.sut.configure(isLoading: true, error: nil)

        // THEN - Should show loading state
        XCTAssertTrue(self.sut.activityIndicator.isAnimating, "Spinner should start")
        XCTAssertTrue(self.sut.errorLabel.isHidden, "Error label should hide")
        XCTAssertTrue(self.sut.retryButton.isHidden, "Retry button should hide")
    }

    func testStateTransition_ErrorToIdle() {
        // GIVEN - Footer in error state
        self.sut.configure(isLoading: false, error: "Error")

        // WHEN - Transition to idle state
        self.sut.configure(isLoading: false, error: nil)

        // THEN - All elements should be hidden
        XCTAssertFalse(self.sut.activityIndicator.isAnimating, "Spinner should not be animating")
        XCTAssertTrue(self.sut.errorLabel.isHidden, "Error label should be hidden")
        XCTAssertTrue(self.sut.retryButton.isHidden, "Retry button should be hidden")
    }

    // MARK: - Multiple Configuration Tests

    func testMultipleConfigure_MaintainsCorrectState() {
        // GIVEN - Footer view

        // WHEN - Configure multiple times rapidly
        self.sut.configure(isLoading: true, error: nil)
        self.sut.configure(isLoading: false, error: "Error 1")
        self.sut.configure(isLoading: false, error: "Error 2")

        // THEN - Should maintain last configuration
        XCTAssertEqual(self.sut.errorLabel.text, "Error 2", "Should show most recent error")
        XCTAssertFalse(self.sut.errorLabel.isHidden, "Error label should be visible")
    }
}
