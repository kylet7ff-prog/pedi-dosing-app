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

    // Task 3.5: the arrest view for a color shows only that color's
    // cardiac arrest medications — Testred's arrest medication in the
    // fixture is Testdrug; Testmed's Testred dose is not an arrest dose
    // and must not appear.
    @MainActor
    func testArrestViewShowsOnlyArrestMedications() throws {
        let app = XCUIApplication()
        app.launch()

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.staticTexts["Testdrug"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["5 mg (fake)"].exists)
        XCTAssertFalse(app.staticTexts["Testmed"].exists)
    }

    // Task 3.5: when the guide has no defibrillation settings for a
    // color (Testgreen in the fixture), the arrest view omits the
    // Defibrillation section entirely — never placeholder joules.
    @MainActor
    func testArrestViewOmitsDefibSectionWhenNoVerifiedData() throws {
        let app = XCUIApplication()
        app.launch()

        let thirdColor = app.staticTexts["Testgreen"]
        XCTAssertTrue(thirdColor.waitForExistence(timeout: 5))
        thirdColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.navigationBars["Cardiac Arrest"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Defibrillation"].exists)
        XCTAssertFalse(app.staticTexts["2 J (fake)"].exists)
    }

    // Task 4.2: tapping RECORD on a medication screen records the dose
    // with the exact time — the confirmation with the recorded time
    // appears. (Appearance in the call log itself is proven end to end
    // by the Task 4.3 tests.)
    @MainActor
    func testRecordButtonAddsRecordToCurrentLog() throws {
        let app = XCUIApplication()
        app.launch()

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        XCTAssertTrue(recordButton.isEnabled)
        recordButton.tap()

        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.label.contains("Recorded"))
    }

    // Task 4.2 (extra, beyond the plan's named test): the record
    // buttons on the cardiac arrest view's medication rows record the
    // same way — arrest doses are recorded from this screen mid-call.
    @MainActor
    func testArrestViewRecordButtonAddsRecordToCurrentLog() throws {
        let app = XCUIApplication()
        app.launch()

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.staticTexts["Testdrug"].waitForExistence(timeout: 5))
        let recordButton = app.buttons["recordDoseButton"].firstMatch
        XCTAssertTrue(recordButton.isEnabled)
        recordButton.tap()

        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.label.contains("Recorded"))
    }
}
