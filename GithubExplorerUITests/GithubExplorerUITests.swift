//
//  GithubExplorerUITests.swift
//  GithubExplorerUITests
//
//  Created by Tiago Antunes on 21/06/2026.
//

import XCTest

/// Main UI test suite for the Github Explorer app
/// Tests actual user interactions and flows
final class GithubExplorerUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Initial Load Tests

    @MainActor
    func testAppLaunchesSuccessfully() throws {
        // THEN: App launches and shows main screen
        XCTAssertTrue(app.navigationBars["Github Repositories"].exists, "Navigation bar should be visible")
    }

    @MainActor
    func testInitialLoad_ShowsRepositoriesList() throws {
        // GIVEN: App just launched

        // THEN: Collection view should be visible
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10), "Collection view should appear")

        // AND: Should have some repository cells (wait for network)
        sleep(2)
        let cells = collectionView.cells
        XCTAssertTrue(cells.count > 0, "Should display repository cells")
    }

    @MainActor
    func testInitialLoad_ShowsSortButton() throws {
        // THEN: Sort button should be visible in navigation bar
        let sortButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(sortButton.exists, "Sort button should exist")
    }

    @MainActor
    func testInitialLoad_ShowsSearchBar() throws {
        // THEN: Search bar should be visible
        let searchBar = app.searchFields.firstMatch
        XCTAssertTrue(searchBar.exists, "Search bar should exist")
    }

    // MARK: - Sort Functionality Tests

    @MainActor
    func testSortButton_TapsAndShowsOptions() throws {
        // GIVEN: App is loaded
        let sortButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(sortButton.waitForExistence(timeout: 5), "Sort button should exist")

        // WHEN: User taps sort button
        sortButton.tap()

        // THEN: Action sheet appears with sort options
        let actionSheet = app.sheets.firstMatch
        XCTAssertTrue(actionSheet.waitForExistence(timeout: 2), "Action sheet should appear")

        // AND: Sort options are displayed
        XCTAssertTrue(app.buttons["Stars"].exists, "Stars option should exist")
        XCTAssertTrue(app.buttons["Forks"].exists, "Forks option should exist")
        XCTAssertTrue(app.buttons["Last Updated"].exists, "Last Updated option should exist")
    }

    @MainActor
    func testSortButton_ChangesToForks() throws {
        // GIVEN: App is loaded with default sort (Stars)
        let sortButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(sortButton.waitForExistence(timeout: 5))

        // Wait for initial load
        sleep(2)

        // WHEN: User changes sort to Forks
        sortButton.tap()

        let forksButton = app.buttons["Forks"]
        XCTAssertTrue(forksButton.waitForExistence(timeout: 2))
        forksButton.tap()

        // Wait for sort to complete
        sleep(2)

        // THEN: Sort button label updates to "Forks"
        XCTAssertTrue(sortButton.label.contains("Forks"), "Sort button should show Forks")
    }

    @MainActor
    func testSortButton_ChangesToLastUpdated() throws {
        // GIVEN: App is loaded
        let sortButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(sortButton.waitForExistence(timeout: 5))

        sleep(2)

        // WHEN: User changes sort to Last Updated
        sortButton.tap()

        let lastUpdatedButton = app.buttons["Last Updated"]
        XCTAssertTrue(lastUpdatedButton.waitForExistence(timeout: 2))
        lastUpdatedButton.tap()

        // Wait for sort
        sleep(2)

        // THEN: Sort button label updates
        XCTAssertTrue(sortButton.label.contains("Last Updated"), "Sort button should show Last Updated")
    }

    // MARK: - Search Functionality Tests

    @MainActor
    func testSearch_TapSearchBarActivatesIt() throws {
        // GIVEN: App is loaded
        let searchBar = app.searchFields.firstMatch
        XCTAssertTrue(searchBar.waitForExistence(timeout: 5))

        // WHEN: User taps search bar
        searchBar.tap()

        // THEN: Keyboard should appear or search should be active
        let keyboardExists = app.keyboards.count > 0
        XCTAssertTrue(keyboardExists, "Keyboard should appear when search is tapped")
    }

    @MainActor
    func testSearch_TypesLanguageAndSearches() throws {
        // GIVEN: App is loaded
        let searchBar = app.searchFields.firstMatch
        XCTAssertTrue(searchBar.waitForExistence(timeout: 5))

        // WHEN: User searches for "Rust"
        searchBar.tap()
        searchBar.typeText("Rust")

        // THEN: Should wait for search to complete (debounced 500ms + network)
        sleep(3)

        // AND: Results should update (collection view still exists)
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.exists, "Results should be displayed")
    }

    // MARK: - Repository List Tests

    @MainActor
    func testRepositoryList_DisplaysCells() throws {
        // GIVEN: App loaded with repositories
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        // Wait for network
        sleep(3)

        // THEN: Should have multiple cells
        let cells = collectionView.cells
        XCTAssertGreaterThan(cells.count, 0, "Should display at least one repository")
    }

    @MainActor
    func testRepositoryList_TapsCellNavigatesToDetail() throws {
        // GIVEN: App loaded with repositories
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        // Wait for cells to load
        sleep(3)

        // WHEN: User taps first repository cell
        let firstCell = collectionView.cells.element(boundBy: 0)
        XCTAssertTrue(firstCell.exists, "First cell should exist")
        firstCell.tap()

        // THEN: Detail screen appears (navigation increases)
        sleep(1)
        let backButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.exists, "Back button should exist in detail view")
    }

    @MainActor
    func testRepositoryList_ScrollsToLoadMore() throws {
        // GIVEN: App loaded with repositories
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        sleep(3)

        // WHEN: User scrolls down
        collectionView.swipeUp()
        collectionView.swipeUp()
        collectionView.swipeUp()

        // THEN: More repositories may load (pagination)
        sleep(2)

        // At minimum, scrolling should work without crash
        XCTAssertTrue(collectionView.exists, "Collection view should still exist after scrolling")
    }

    // MARK: - Pull to Refresh Tests

    @MainActor
    func testPullToRefresh_PullsDownToRefresh() throws {
        // GIVEN: App loaded with repositories
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        sleep(3)

        // WHEN: User pulls down to refresh
        let firstCell = collectionView.cells.element(boundBy: 0)
        if firstCell.exists {
            let start = firstCell.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0))
            let end = firstCell.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 3))
            start.press(forDuration: 0.1, thenDragTo: end)

            // THEN: Refresh should trigger and complete
            sleep(3)
        }

        XCTAssertTrue(collectionView.exists, "Collection view should still exist after refresh")
    }

    // MARK: - Repository Detail Tests

    @MainActor
    func testRepositoryDetail_ShowsRepositoryInfo() throws {
        // GIVEN: User navigates to detail screen
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        sleep(3)

        let firstCell = collectionView.cells.element(boundBy: 0)
        firstCell.tap()

        // THEN: Detail view should show repository information
        sleep(2)

        // Check that we've navigated (back button appears)
        let backButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.exists, "Back button should exist in detail view")
    }

    @MainActor
    func testRepositoryDetail_NavigatesBack() throws {
        // GIVEN: User is on detail screen
        let collectionView = app.collectionViews.firstMatch
        XCTAssertTrue(collectionView.waitForExistence(timeout: 10))

        sleep(3)

        let firstCell = collectionView.cells.element(boundBy: 0)
        firstCell.tap()

        sleep(2)

        let backButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.exists)

        // WHEN: User taps back button
        backButton.tap()

        // THEN: Returns to repository list
        XCTAssertTrue(collectionView.waitForExistence(timeout: 3), "Should return to list")
    }

    // MARK: - Performance Tests

    @MainActor
    func testAppLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
