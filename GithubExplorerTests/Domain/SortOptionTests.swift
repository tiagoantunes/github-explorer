//
//  SortOptionTests.swift
//  GithubExplorerTests
//
//  Created by Tiago Antunes on 22/06/2026.
//  Copyright © 2026 Tiago Antunes. All rights reserved.
//

import XCTest
@testable import GithubExplorer

final class SortOptionTests: XCTestCase {

    // MARK: - All Cases Tests

    func testAllCases_ContainsThreeOptions() {
        // GIVEN - All sort options
        let allCases = SortOption.allCases

        // THEN - Should have exactly 3 cases
        XCTAssertEqual(allCases.count, 3, "Should have exactly 3 sort options")
        XCTAssertTrue(allCases.contains(.stars), "Should contain stars option")
        XCTAssertTrue(allCases.contains(.forks), "Should contain forks option")
        XCTAssertTrue(allCases.contains(.updated), "Should contain updated option")
    }

    // MARK: - API Value Tests

    func testApiValue_MatchesRawValue() {
        // GIVEN - All sort options
        let stars = SortOption.stars
        let forks = SortOption.forks
        let updated = SortOption.updated

        // THEN - API values should match raw values
        XCTAssertEqual(stars.apiValue, "stars", "Stars API value should be 'stars'")
        XCTAssertEqual(forks.apiValue, "forks", "Forks API value should be 'forks'")
        XCTAssertEqual(updated.apiValue, "updated", "Updated API value should be 'updated'")

        // Verify they match raw values
        XCTAssertEqual(stars.apiValue, stars.rawValue)
        XCTAssertEqual(forks.apiValue, forks.rawValue)
        XCTAssertEqual(updated.apiValue, updated.rawValue)
    }

    // MARK: - Display Name Tests

    func testDisplayName_ReturnsLocalizedString() {
        // GIVEN - All sort options
        let stars = SortOption.stars
        let forks = SortOption.forks
        let updated = SortOption.updated

        // THEN - Display names should not be empty (localization keys must exist)
        XCTAssertFalse(stars.displayName.isEmpty, "Stars display name should not be empty")
        XCTAssertFalse(forks.displayName.isEmpty, "Forks display name should not be empty")
        XCTAssertFalse(updated.displayName.isEmpty, "Updated display name should not be empty")

        // Verify they're different (not using fallback)
        XCTAssertNotEqual(stars.displayName, forks.displayName)
        XCTAssertNotEqual(stars.displayName, updated.displayName)
        XCTAssertNotEqual(forks.displayName, updated.displayName)
    }

    func testDisplayName_ReturnsReadableStrings() {
        // GIVEN - Sort options
        let stars = SortOption.stars
        let forks = SortOption.forks
        let updated = SortOption.updated

        // THEN - Display names should be user-friendly (check expected values)
        XCTAssertEqual(stars.displayName, "Stars", "Stars should display as 'Stars'")
        XCTAssertEqual(forks.displayName, "Forks", "Forks should display as 'Forks'")
        XCTAssertEqual(updated.displayName, "Last Updated", "Updated should display as 'Last Updated'")
    }

    // MARK: - Icon Name Tests

    func testIconName_ReturnsSFSymbol() {
        // GIVEN - All sort options
        let stars = SortOption.stars
        let forks = SortOption.forks
        let updated = SortOption.updated

        // THEN - Should return correct SF Symbol names
        XCTAssertEqual(stars.iconName, "star.fill", "Stars icon should be 'star.fill'")
        XCTAssertEqual(forks.iconName, "tuningfork", "Forks icon should be 'tuningfork'")
        XCTAssertEqual(updated.iconName, "clock.fill", "Updated icon should be 'clock.fill'")
    }

    func testIconName_AllIconsUnique() {
        // GIVEN - All sort options
        let allIcons = SortOption.allCases.map { $0.iconName }

        // THEN - All icons should be unique
        let uniqueIcons = Set(allIcons)
        XCTAssertEqual(allIcons.count, uniqueIcons.count, "All icon names should be unique")
    }

    // MARK: - Equatable Tests

    func testEquatable_WorksCorrectly() {
        // GIVEN - Sort options
        let stars1 = SortOption.stars
        let stars2 = SortOption.stars
        let forks = SortOption.forks

        // THEN - Equality should work correctly
        XCTAssertEqual(stars1, stars2, "Same options should be equal")
        XCTAssertNotEqual(stars1, forks, "Different options should not be equal")
    }

    // MARK: - Raw Value Initialization Tests

    func testRawValue_Initialization() {
        // GIVEN - Raw value strings
        let starsRaw = "stars"
        let forksRaw = "forks"
        let updatedRaw = "updated"
        let invalidRaw = "invalid"

        // WHEN - Initialize from raw values
        let stars = SortOption(rawValue: starsRaw)
        let forks = SortOption(rawValue: forksRaw)
        let updated = SortOption(rawValue: updatedRaw)
        let invalid = SortOption(rawValue: invalidRaw)

        // THEN - Valid raw values should initialize correctly
        XCTAssertEqual(stars, .stars, "Should initialize .stars from 'stars'")
        XCTAssertEqual(forks, .forks, "Should initialize .forks from 'forks'")
        XCTAssertEqual(updated, .updated, "Should initialize .updated from 'updated'")
        XCTAssertNil(invalid, "Invalid raw value should return nil")
    }

    func testRawValue_CaseInsensitive() {
        // GIVEN - Mixed case raw values
        let uppercaseStars = SortOption(rawValue: "STARS")
        let mixedCaseForks = SortOption(rawValue: "Forks")

        // THEN - Should be case-sensitive (fail on wrong case)
        XCTAssertNil(uppercaseStars, "Should be case-sensitive, uppercase should fail")
        XCTAssertNil(mixedCaseForks, "Should be case-sensitive, mixed case should fail")
    }

    // MARK: - Integration Tests

    func testAllProperties_Consistency() {
        // GIVEN - All sort options
        let allOptions = SortOption.allCases

        // THEN - Each option should have all properties set
        for option in allOptions {
            XCTAssertFalse(option.displayName.isEmpty, "\(option) should have display name")
            XCTAssertFalse(option.iconName.isEmpty, "\(option) should have icon name")
            XCTAssertFalse(option.apiValue.isEmpty, "\(option) should have API value")
            XCTAssertEqual(option.apiValue, option.rawValue, "\(option) API value should match raw value")
        }
    }
}
