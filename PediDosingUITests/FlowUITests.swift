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

    // Task 3.2: the fixture colors are listed smallest to largest.
    @MainActor
    func testColorsListedSmallestToLargest() throws {
        let app = XCUIApplication()
        app.launch()

        let testred = app.staticTexts["Testred"]
        let testblue = app.staticTexts["Testblue"]
        let testgreen = app.staticTexts["Testgreen"]
        XCTAssertTrue(testred.waitForExistence(timeout: 5))
        XCTAssertTrue(testblue.exists)
        XCTAssertTrue(testgreen.exists)
        XCTAssertLessThan(testred.frame.minY, testblue.frame.minY)
        XCTAssertLessThan(testblue.frame.minY, testgreen.frame.minY)
    }

    // Task 3.3 (hard requirement): on a color screen, the CARDIAC
    // ARREST button is the first element, above the medication list.
    @MainActor
    func testCardiacArrestButtonIsFirstElementOnColorScreen() throws {
        let app = XCUIApplication()
        app.launch()

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))

        let firstMedication = app.staticTexts["Testmed"]
        XCTAssertTrue(firstMedication.exists)
        XCTAssertLessThan(arrestButton.frame.minY, firstMedication.frame.minY)
    }

    // Task 3.4: a medication screen shows the dose and the draw-up
    // volume for the selected color, exactly as the guide data states.
    @MainActor
    func testMedicationDetailShowsDoseAndVolume() throws {
        let app = XCUIApplication()
        app.launch()

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        XCTAssertTrue(app.staticTexts["10 mg (fake)"].waitForExistence(timeout: 5))
        let volume = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "10 mL (fake)")
        ).firstMatch
        XCTAssertTrue(volume.exists)
    }
}
