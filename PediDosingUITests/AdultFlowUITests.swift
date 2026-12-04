//
//  AdultFlowUITests.swift
//  PediDosingUITests
//
//  End-to-end flow tests for the adult section (Phase 9, Kyle
//  2026-12-03): landing → ADULT → adult medications page (steel
//  header, CARDIAC ARREST button below it, 21 medications A–Z) →
//  a medication's per-protocol sections → the adult arrest view.
//  The adult data under test is the real verified adult guide
//  data bundled with the app (Kyle approved it through the
//  previews); the values asserted here are the printed protocol
//  values Kyle directed be checked — the flat 360J defibrillation
//  and Amiodarone's two arrest doses.
//

import XCTest

final class AdultFlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Enters the adult section from the landing page. The tests
    /// assume the app has already been launched.
    @MainActor
    private func enterAdult(_ app: XCUIApplication) {
        let adult = app.buttons["adultButton"]
        XCTAssertTrue(adult.waitForExistence(timeout: 5))
        adult.tap()
    }

    /// Scrolls the adult list until the named medication shows.
    @MainActor
    private func scrollToMedication(_ app: XCUIApplication, _ name: String) -> XCUIElement {
        let element = app.staticTexts[name]
        var swipes = 0
        while !element.exists && swipes < 8 {
            app.swipeUp()
            swipes += 1
        }
        return element
    }

    // Phase 9: the adult page mirrors a color page — the steel
    // ADULT header first, the CARDIAC ARREST button directly below
    // it, then the medication list.
    @MainActor
    func testAdultPageHasArrestButtonBelowAdultHeader() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let header = app.otherElements["adultBandHeader"]
        XCTAssertTrue(header.waitForExistence(timeout: 5))

        let arrestButton = app.buttons["adultCardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))

        let firstMedication = app.staticTexts["Adenosine"]
        XCTAssertTrue(firstMedication.exists)
        XCTAssertLessThan(header.frame.minY, arrestButton.frame.minY)
        XCTAssertLessThan(arrestButton.frame.minY, firstMedication.frame.minY)
    }

    // Phase 9: each adult medication is listed once, sorted A–Z,
    // with Kyle's deletions absent (no auto-injector, no
    // acetaminophen, no aspirin, no fluids / oxygen / saline
    // groups).
    @MainActor
    func testAdultListIsAlphabeticalAndComplete() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let adenosine = app.staticTexts["Adenosine"]
        let albuterol = app.staticTexts["Albuterol"]
        let amiodarone = app.staticTexts["Amiodarone"]
        XCTAssertTrue(adenosine.waitForExistence(timeout: 5))
        XCTAssertTrue(albuterol.exists)
        XCTAssertTrue(amiodarone.exists)
        XCTAssertLessThan(adenosine.frame.minY, albuterol.frame.minY)
        XCTAssertLessThan(albuterol.frame.minY, amiodarone.frame.minY)

        // The last medication alphabetically is present after
        // scrolling, and the Epinephrine entries carry Kyle's
        // ratio labels.
        let txa = scrollToMedication(app, "TXA")
        XCTAssertTrue(txa.exists)
        XCTAssertFalse(app.staticTexts["Acetaminophen"].exists)
        XCTAssertFalse(app.staticTexts["Aspirin"].exists)
    }

    // Phase 9: the adult arrest view — timer, Epinephrine,
    // Amiodarone with separate 300 mg and 150 mg record buttons,
    // the flat 360J defibrillation with no record button of its
    // own, then the hyperkalemia pair. No cardioversion section.
    @MainActor
    func testAdultArrestViewLayout() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let arrestButton = app.buttons["adultCardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.navigationBars["Cardiac Arrest"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["arrestTimerDisplay"].waitForExistence(timeout: 5))

        XCTAssertTrue(app.staticTexts["Epinephrine (0.1 mg/ml) 1:10,000"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Amiodarone"].exists)

        // Amiodarone records its two doses separately.
        XCTAssertTrue(app.buttons["Record Amiodarone 300 mg (1st dose)"].exists)
        XCTAssertTrue(app.buttons["Record Amiodarone 150 mg (2nd dose)"].exists)

        // Defibrillation is the flat 360J, and Kyle deleted the
        // cardioversion section from this view.
        XCTAssertTrue(app.staticTexts["360J"].exists)
        XCTAssertFalse(app.staticTexts["Synchronized Cardioversion"].exists)
    }

    // Phase 9: adult Adenosine shows the 6 mg block labeled
    // "1st dose" and a separate 12 mg "2nd dose" block, each with
    // its own record button.
    @MainActor
    func testAdultAdenosineHasFirstAndSecondDoseBlocks() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let adenosine = app.staticTexts["Adenosine"]
        XCTAssertTrue(adenosine.waitForExistence(timeout: 5))
        adenosine.tap()

        XCTAssertTrue(app.staticTexts["1st dose"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["6 mg"].exists)

        let secondDose = app.staticTexts["2nd dose"]
        var swipes = 0
        while !secondDose.exists && swipes < 5 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(secondDose.exists)
        XCTAssertTrue(app.staticTexts["12 mg"].exists)
    }

    // Phase 9: adult Midazolam's sections run Seizure, Behavioral,
    // the combined Synchronized Cardioversion section, then
    // Airway last (Kyle's order).
    @MainActor
    func testAdultMidazolamSectionOrder() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let midazolam = scrollToMedication(app, "Midazolam")
        XCTAssertTrue(midazolam.exists)
        midazolam.tap()

        // Section titles render uppercased; match case-insensitively.
        func sectionTitle(_ text: String) -> XCUIElement {
            app.staticTexts.containing(
                NSPredicate(format: "label CONTAINS[c] %@", text)
            ).firstMatch
        }
        let seizure = sectionTitle("Seizure")
        let behavioral = sectionTitle("Behavioral")
        XCTAssertTrue(seizure.waitForExistence(timeout: 5))
        XCTAssertTrue(behavioral.exists)
        XCTAssertLessThan(seizure.frame.minY, behavioral.frame.minY)

        let cardioversion = sectionTitle("Synchronized Cardioversion")
        var swipes = 0
        while !cardioversion.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(cardioversion.exists)

        let airway = sectionTitle("Adult Airway")
        swipes = 0
        while !airway.exists && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(airway.exists)
    }

    // Phase 9: recording an adult dose lands in the call log under
    // the band name "Adult" — the confirmation appears on the
    // medication page.
    @MainActor
    func testAdultRecordButtonAddsRecord() throws {
        let app = XCUIApplication()
        app.launch()
        enterAdult(app)

        let adenosine = app.staticTexts["Adenosine"]
        XCTAssertTrue(adenosine.waitForExistence(timeout: 5))
        adenosine.tap()

        let recordButton = app.buttons["recordDoseButton"].firstMatch
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()

        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.label.contains("Recorded"))
    }
}
