//
//  FlowUITests.swift
//  PediDosingUITests
//
//  End-to-end flow tests (Phase 3): launch → landing page → color
//  list → color detail → medication detail / cardiac arrest view.
//  (Phase 9 made the landing page the root; the pediatric tests
//  enter through its PEDIATRIC button.) The app under test runs
//  on the synthetic FIXTURE-0 guide bundled with it — no clinical
//  values appear in these tests.
//

import XCTest

final class FlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Enters the pediatric section from the landing page
    /// (Phase 9). The pediatric tests assume the app has already
    /// been launched.
    @MainActor
    private func enterPediatric(_ app: XCUIApplication) {
        let pediatric = app.buttons["pediatricButton"]
        XCTAssertTrue(pediatric.waitForExistence(timeout: 5))
        pediatric.tap()
    }

    // Task 3.1, as amended by Phase 9 (Kyle, 2026-12-03): the app
    // launches to the landing page — PEDIATRIC and ADULT buttons,
    // no subtitle text — and PEDIATRIC leads to the home color
    // list, with the active guide's version and date in the footer.
    @MainActor
    func testAppLaunchesToLandingThenColorList() throws {
        let app = XCUIApplication()
        app.launch()

        let pediatric = app.buttons["pediatricButton"]
        XCTAssertTrue(pediatric.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["adultButton"].exists)
        XCTAssertTrue(app.staticTexts["CONTRA COSTA FIRE"].exists)

        pediatric.tap()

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
        enterPediatric(app)

        let testred = app.staticTexts["Testred"]
        let testblue = app.staticTexts["Testblue"]
        let testgreen = app.staticTexts["Testgreen"]
        XCTAssertTrue(testred.waitForExistence(timeout: 5))
        XCTAssertTrue(testblue.exists)
        XCTAssertTrue(testgreen.exists)
        XCTAssertLessThan(testred.frame.minY, testblue.frame.minY)
        XCTAssertLessThan(testblue.frame.minY, testgreen.frame.minY)
    }

    // Task 3.3, as amended by Kyle (2026-12-03): on a color screen,
    // the order at the top is the color band header first, then the
    // CARDIAC ARREST button directly below it, then the medication
    // list. (This refines the original Task 3.3 "button is the first
    // element" placement — the button remains the first element of
    // the medication-list area, under the band header.)
    @MainActor
    func testCardiacArrestButtonIsBelowBandHeaderOnColorScreen() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let bandHeader = app.otherElements["colorBandHeader"]
        XCTAssertTrue(bandHeader.waitForExistence(timeout: 5))

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))

        let firstMedication = app.staticTexts["Testmed"]
        XCTAssertTrue(firstMedication.exists)
        XCTAssertLessThan(bandHeader.frame.minY, arrestButton.frame.minY)
        XCTAssertLessThan(arrestButton.frame.minY, firstMedication.frame.minY)
    }

    // Task 3.4: a medication screen shows the dose and the draw-up
    // volume for the selected color, exactly as the guide data states.
    @MainActor
    func testMedicationDetailShowsDoseAndVolume() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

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

    // Task 3.4, as amended by Kyle (2026-12-03): the medication
    // detail header — the medication name over the band line — sits
    // on a background of the band's own color (Theme.bandColor /
    // Theme.onBandColor, spec §3.2), the same treatment as the
    // color screen's band header, pinned above the draw-up volume
    // hero.
    @MainActor
    func testMedicationDetailHeaderShowsMedicationAndBand() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let header = app.otherElements["medicationDetailHeader"]
        XCTAssertTrue(header.waitForExistence(timeout: 5))
        XCTAssertEqual(header.label, "Testmed, Testred, 1 to 2 kilograms")

        let volume = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "10 mL (fake)")
        ).firstMatch
        XCTAssertTrue(volume.exists)
        XCTAssertLessThan(header.frame.minY, volume.frame.minY)
    }

    // Task 3.5: the arrest view for a color shows only that color's
    // cardiac arrest medications — Testred's arrest medication in the
    // fixture is Testdrug; Testmed's Testred dose is not an arrest dose
    // and must not appear.
    @MainActor
    func testArrestViewShowsOnlyArrestMedications() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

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

    // Arrest timer (Kyle amendment, 2026-12-03): the timer starts
    // automatically when the arrest view opens — no Start tap — so
    // the Stop control is showing on arrival and the Start control
    // is not. Stopping manually swaps Stop for Start, which restarts
    // the clock from zero. (The voice announcements themselves are
    // unit-tested against a fake speaker — ArrestTimerTests.)
    // Hold-to-activate (Kyle amendment, 2026-12-03): Stop and
    // Start/restart each need a one-second press-and-hold, so a
    // stray touch mid-arrest can't stop or reset the clock — a
    // quick tap on either control does nothing.
    @MainActor
    func testArrestViewAutoStartsTimerWhenOpened() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.navigationBars["Cardiac Arrest"].waitForExistence(timeout: 5))

        let timerDisplay = app.staticTexts["arrestTimerDisplay"]
        XCTAssertTrue(timerDisplay.waitForExistence(timeout: 5))

        // Auto-started on entry: Stop is up with no Start tap, and
        // Start is nowhere on the screen.
        let stopButton = app.buttons["arrestTimerStopButton"]
        XCTAssertTrue(stopButton.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["arrestTimerStartButton"].exists)

        // A quick tap on Stop must NOT stop the timer: Stop stays
        // up and Start never appears.
        stopButton.tap()
        XCTAssertFalse(app.buttons["arrestTimerStartButton"].waitForExistence(timeout: 1))
        XCTAssertTrue(stopButton.exists)

        // A one-second hold on Stop stops the clock: the control
        // freezes and offers Start to restart it from zero.
        stopButton.press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["arrestTimerStartButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["arrestTimerStopButton"].exists)
    }

    // Hold-to-activate (Kyle amendment, 2026-12-03): the
    // Start/restart control is guarded the same way as Stop — an
    // accidental tap on it must not reset the clock; only a
    // one-second hold restarts the timer.
    @MainActor
    func testArrestTimerQuickTapOnStartDoesNotRestartTimer() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        XCTAssertTrue(app.navigationBars["Cardiac Arrest"].waitForExistence(timeout: 5))

        // Stop the auto-started timer with a hold, reaching Start.
        let stopButton = app.buttons["arrestTimerStopButton"]
        XCTAssertTrue(stopButton.waitForExistence(timeout: 5))
        stopButton.press(forDuration: 1.2)

        let startButton = app.buttons["arrestTimerStartButton"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))

        // A quick tap on Start must NOT restart the timer: Start
        // stays up and Stop never appears.
        startButton.tap()
        XCTAssertFalse(app.buttons["arrestTimerStopButton"].waitForExistence(timeout: 1))
        XCTAssertTrue(startButton.exists)

        // A one-second hold on Start restarts the clock: Stop is
        // back up and Start is gone.
        startButton.press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["arrestTimerStopButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["arrestTimerStartButton"].exists)
    }

    // Task 3.5: when the guide has no defibrillation settings for a
    // color (Testgreen in the fixture), the arrest view omits the
    // Defibrillation section entirely — never placeholder joules.
    @MainActor
    func testArrestViewOmitsDefibSectionWhenNoVerifiedData() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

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
        enterPediatric(app)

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
        enterPediatric(app)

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

    // Task 4.3: a dose recorded on the medication screen appears in
    // the Current Call log reached from the home toolbar.
    @MainActor
    func testRecordedDoseAppearsInCurrentCallLog() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()
        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))

        // Back out to Home: medication detail → color detail → home.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let currentCallButton = app.buttons["currentCallButton"]
        XCTAssertTrue(currentCallButton.waitForExistence(timeout: 5))
        currentCallButton.tap()

        XCTAssertTrue(app.staticTexts["Testmed"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["10 mg (fake)"].exists)
    }

    // Task 4.3: starting a new call empties the Current Call log, and
    // the ended call remains listed under Past Calls.
    @MainActor
    func testStartNewCallKeepsOldLogInPastCalls() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        // Record a dose so the current call has content.
        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()
        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        // Open the current call and start a new one.
        let currentCallButton = app.buttons["currentCallButton"]
        XCTAssertTrue(currentCallButton.waitForExistence(timeout: 5))
        currentCallButton.tap()
        XCTAssertTrue(app.staticTexts["Testmed"].waitForExistence(timeout: 5))

        let startButton = app.buttons["startNewCallButton"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))
        startButton.tap()

        // The current call is now the new, empty log.
        let emptyText = app.staticTexts.matching(identifier: "noRecordsText").firstMatch
        XCTAssertTrue(emptyText.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Testmed"].exists)

        // The ended call remains under Past Calls.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        let pastCallsButton = app.buttons["pastCallsButton"]
        XCTAssertTrue(pastCallsButton.waitForExistence(timeout: 5))
        pastCallsButton.tap()

        let pastRow = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "record")
        ).firstMatch
        XCTAssertTrue(pastRow.waitForExistence(timeout: 5))
    }

    // Task 4.3 (extra, beyond the plan's named tests): a past log can
    // be deleted — swipe, then confirm — and disappears from the list.
    // Deletion is the one action in the app that asks first.
    @MainActor
    func testDeletePastLogRemovesItFromList() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        // Create a past log: record a dose, then end the call.
        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()
        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let currentCallButton = app.buttons["currentCallButton"]
        XCTAssertTrue(currentCallButton.waitForExistence(timeout: 5))
        currentCallButton.tap()

        let startButton = app.buttons["startNewCallButton"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))
        startButton.tap()

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let pastCallsButton = app.buttons["pastCallsButton"]
        XCTAssertTrue(pastCallsButton.waitForExistence(timeout: 5))
        pastCallsButton.tap()

        let firstRowText = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "record")
        ).firstMatch
        XCTAssertTrue(firstRowText.waitForExistence(timeout: 5))
        let rowsBefore = app.cells.count
        XCTAssertGreaterThan(rowsBefore, 0)

        app.cells.element(boundBy: 0).swipeLeft()
        let swipeDelete = app.buttons["Delete"]
        XCTAssertTrue(swipeDelete.waitForExistence(timeout: 5))
        swipeDelete.tap()

        // The confirmation dialog's Delete is a separate button.
        let confirmDelete = app.buttons["Delete"]
        XCTAssertTrue(confirmDelete.waitForExistence(timeout: 5))
        confirmDelete.tap()

        let deadline = Date().addingTimeInterval(5)
        while app.cells.count != rowsBefore - 1 && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.2)
        }
        XCTAssertEqual(app.cells.count, rowsBefore - 1)
    }

    // Amendment (Kyle, 2026-12-03) superseding Task 4.4: the
    // Defibrillation section renders WITHOUT record buttons —
    // shocks are automatically recorded on the heart monitor, so
    // the app offers no way to record them. The section itself,
    // with its joules, still renders wherever the guide carries
    // defib settings for the color. Uses the fixture's defib data
    // for Testred.
    @MainActor
    func testDefibrillationSectionHasNoRecordButtons() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        // The Defibrillation section and its joules render.
        let defibHeader = app.staticTexts["Defibrillation"]
        XCTAssertTrue(defibHeader.waitForExistence(timeout: 5))
        let joules = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "2 J (fake)")
        ).firstMatch
        XCTAssertTrue(joules.waitForExistence(timeout: 5))

        // But neither shock has a record button.
        XCTAssertFalse(app.buttons["recordFirstShockButton"].exists)
        XCTAssertFalse(app.buttons["recordSubsequentShockButton"].exists)
    }

    // Task 5.3: both export actions are offered on the log view —
    // NEMSIS XML (primary) and the plain-text timeline (fallback if
    // the Task 5.2 ImageTrend gate fails).
    @MainActor
    func testExportButtonsPresentOnLogView() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        // Record a dose so the current call has content to export.
        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()
        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))

        // Back out to Home: medication detail → color detail → home.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        let currentCallButton = app.buttons["currentCallButton"]
        XCTAssertTrue(currentCallButton.waitForExistence(timeout: 5))
        currentCallButton.tap()

        XCTAssertTrue(app.buttons["exportNEMSISButton"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["exportTimelineButton"].exists)
    }

    // Task 6.2 (plan-named), as amended by Kyle (2026-12-03): at the
    // largest accessibility text size, the color screen's order
    // still holds — band header, then the CARDIAC ARREST button
    // directly below it, then the first medication button. Written
    // at the largest size (Accessibility XXXL), which covers the
    // plan's stated ".accessibility3" check (spec §9.2).
    @MainActor
    func testArrestButtonBelowBandHeaderAtLargestTextSize() throws {
        let app = XCUIApplication()
        app.launchArguments += [
            "-UIPreferredContentSizeCategoryName",
            "UICTContentSizeCategoryAccessibilityXXXL",
        ]
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let bandHeader = app.otherElements["colorBandHeader"]
        XCTAssertTrue(bandHeader.waitForExistence(timeout: 5))

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))

        let firstMedication = app.staticTexts["Testmed"]
        XCTAssertTrue(firstMedication.exists)
        XCTAssertLessThan(bandHeader.frame.minY, arrestButton.frame.minY)
        XCTAssertLessThan(arrestButton.frame.minY, firstMedication.frame.minY)
    }

    // Task 6.2 (extra): at the largest text size the medication
    // screen still reaches everything — the dose and the highlighted
    // draw-up volume are present, and the RECORD button can be
    // scrolled to and tapped. Nothing clips away (spec §9.2).
    @MainActor
    func testMedicationDetailReachableAtLargestTextSize() throws {
        let app = XCUIApplication()
        app.launchArguments += [
            "-UIPreferredContentSizeCategoryName",
            "UICTContentSizeCategoryAccessibilityXXXL",
        ]
        app.launch()
        enterPediatric(app)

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

        let recordButton = app.buttons["recordDoseButton"]
        var swipes = 0
        while !recordButton.isHittable && swipes < 5 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(recordButton.isHittable)
        recordButton.tap()

        let confirmation = app.staticTexts.matching(identifier: "recordConfirmation").firstMatch
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
    }

    // Kyle's refinement (2026-12-03, Phase 6 plan amendment): the
    // color screen's medication buttons show the entry name only —
    // no dose, no volume, no concentration. Those appear only on
    // the medication's own page.
    @MainActor
    func testColorScreenShowsMedicationNamesOnly() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        XCTAssertTrue(app.staticTexts["Testmed"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Testdrug"].exists)
        XCTAssertFalse(app.staticTexts["10 mg (fake)"].exists)
        XCTAssertFalse(app.staticTexts["5 mg (fake)"].exists)
        XCTAssertFalse(app.staticTexts["10 mL (fake)"].exists)
        XCTAssertFalse(app.staticTexts["1 mg/mL (fake)"].exists)
    }

    // Task 6.2: VoiceOver labels (spec §9.3) — the arrest button
    // reads "Cardiac Arrest", not its all-caps visual text.
    @MainActor
    func testCardiacArrestButtonHasVoiceOverLabel() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        XCTAssertEqual(arrestButton.label, "Cardiac Arrest")
    }

    // Task 6.2: the RECORD button's VoiceOver label names the
    // medication it records (spec §9.3).
    @MainActor
    func testRecordDoseButtonHasVoiceOverLabel() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let medication = app.staticTexts["Testmed"]
        XCTAssertTrue(medication.waitForExistence(timeout: 5))
        medication.tap()

        let recordButton = app.buttons["recordDoseButton"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        XCTAssertEqual(recordButton.label, "Record Testmed")
    }

    // Task 6.2: a color row's VoiceOver label reads its name and
    // weight range as words (spec §9.3). A SwiftUI list link may
    // surface as a button or as a cell, so either is accepted.
    @MainActor
    func testColorRowHasVoiceOverLabel() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let predicate = NSPredicate(format: "label == %@", "Testred, 1 to 2 kilograms")
        let asButton = app.buttons.containing(predicate).firstMatch
        let asCell = app.cells.containing(predicate).firstMatch
        XCTAssertTrue(asButton.waitForExistence(timeout: 5) || asCell.exists)
    }

    // Task 6.2: on the arrest view, every RECORD button — the
    // medication buttons (shocks have no record buttons; Kyle,
    // 2026-12-03) — meets the 56 pt gloved-use floor (spec §9.1).
    @MainActor
    func testArrestViewRecordButtonsMeetMinimumTapHeight() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()

        let arrestButton = app.buttons["cardiacArrestButton"]
        XCTAssertTrue(arrestButton.waitForExistence(timeout: 5))
        arrestButton.tap()

        let medicationRecord = app.buttons["recordDoseButton"].firstMatch
        XCTAssertTrue(medicationRecord.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(medicationRecord.frame.height, 56)
    }

    // Extra (Kyle's direction, 2026-12-03): a left-to-right edge
    // swipe goes back up one layer — NavigationStack's native
    // interactive pop, which nothing in the app may disable
    // (spec §2).
    @MainActor
    func testEdgeSwipeGoesBackOneLevel() throws {
        let app = XCUIApplication()
        app.launch()
        enterPediatric(app)

        let firstColor = app.staticTexts["Testred"]
        XCTAssertTrue(firstColor.waitForExistence(timeout: 5))
        firstColor.tap()
        XCTAssertTrue(app.buttons["cardiacArrestButton"].waitForExistence(timeout: 5))

        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5))
        let finish = app.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.5))
        start.press(forDuration: 0.1, thenDragTo: finish)

        XCTAssertTrue(app.navigationBars["PediTape Colors"].waitForExistence(timeout: 5))
    }
}
