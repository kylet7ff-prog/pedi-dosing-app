//
//  FlowUITests.swift
//  PediDosingUITests
//
//  End-to-end flow tests (Phase 3): launch → color list → color detail
//  → medication detail / cardiac arrest view. The app under test runs
//  on the synthetic FIXTURE-0 guide bundled with it — no clinical
//  values appear in these tests.
//

import XCTest

final class FlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // Task 3.1: the app launches straight to the home color list, with
    // the active guide's version and date in the footer.
    @MainActor
    func testAppLaunchesToColorList() throws {
        let app = XCUIApplication()
        app.launch()

        let listExists = app.collectionViews.firstMatch.waitForExistence(timeout: 5)
            || app.tables.firstMatch.exists
        XCTAssertTrue(listExists)
        XCTAssertTrue(app.staticTexts["Guide: FIXTURE-0 — 1970-01-01"].exists)
    }
}
