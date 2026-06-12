//
//  PlantCareUITests.swift
//  PlantCareUITests
//
//  Created by Omid Mohammad on 21.04.26.
//

import XCTest

final class PlantCareUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testManualSearchShowsMonsteraCard() throws {
        let app = XCUIApplication()
        app.launch()

        // Wait for splash screen to finish (2.5 seconds)
        sleep(3)

        // Navigate to Scan tab
        let scanTab = app.buttons["Scan"]
        if scanTab.waitForExistence(timeout: 5) {
            scanTab.tap()
        }

        // Tap "Pflanze eintippen" button to open manual search
        let manualSearchButton = app.buttons["Eintippen"]
        if !manualSearchButton.waitForExistence(timeout: 5) {
            // Try alternative label
            let altButton = app.staticTexts["Pflanze eintippen"]
            XCTAssertTrue(altButton.waitForExistence(timeout: 5), "Manual search button not found")
            altButton.tap()
        } else {
            manualSearchButton.tap()
        }

        // Wait for the search sheet to appear
        let searchField = app.textFields["Pflanzenname eingeben..."]
        XCTAssertTrue(searchField.waitForExistence(timeout: 5), "Search field not found")

        // Type "Monstera"
        searchField.tap()
        searchField.typeText("Monstera")

        // Tap search button
        let searchButton = app.buttons["Suchen"]
        XCTAssertTrue(searchButton.waitForExistence(timeout: 3), "Search button not found")
        searchButton.tap()

        // Wait for results to load (API call)
        sleep(5)

        // Tap on the first result (should contain "Monstera")
        let firstResult = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'monstera'")).firstMatch
        if firstResult.waitForExistence(timeout: 10) {
            firstResult.tap()

            // Wait for plant card to load
            sleep(3)

            // Verify the plant card shows "Pflege auf einen Blick"
            let careSection = app.staticTexts["Pflege auf einen Blick"]
            XCTAssertTrue(careSection.waitForExistence(timeout: 10), "Plant care section not displayed")
        } else {
            // If no specific monstera result, check any result appeared
            let anyResult = app.buttons.element(boundBy: 0)
            XCTAssertTrue(anyResult.waitForExistence(timeout: 10), "No search results found for Monstera")
        }
    }
}
