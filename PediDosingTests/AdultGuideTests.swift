//
//  AdultGuideTests.swift
//  PediDosingTests
//
//  Adult guide cases (Phase 9): the bundled adult document loads
//  and validates; the presentation catalog groups its 44 entries
//  into the 21 medications of the adult list in Kyle's order and
//  section orders; the arrest plan matches Kyle's arrest layout;
//  and Kyle's notes rule (2026-12-03) is applied — no displayed
//  note says a concentration is missing from the sheet, while
//  notes stating a real printed concentration survive untouched.
//  The adult data here is the real, Kyle-approved extraction —
//  unlike the pediatric side, which stays on the synthetic
//  fixture until Phase 7.
//

import XCTest
@testable import PediDosing

final class AdultGuideTests: XCTestCase {

    private func makeLoadedStore() throws -> AdultGuideStore {
        let store = AdultGuideStore(bundle: Bundle(for: AdultGuideTests.self))
        try store.loadBundled()
        return store
    }

    // MARK: - Bundled load

    func testBundledAdultGuideLoadsAndValidates() throws {
        let store = try makeLoadedStore()
        XCTAssertEqual(store.document.title, "Adult Dosing Guide")
        XCTAssertEqual(store.document.medications.count, 44)
        XCTAssertEqual(store.document.arrest.defibJoules, "360J")
    }

    func testValidatorRejectsEmptyDocument() {
        let empty = AdultGuideDocument(
            title: "",
            source: "",
            medications: [],
            arrest: AdultArrest(framework: "", defibJoules: "", defibNote: "", medications: [])
        )
        XCTAssertThrowsError(try AdultGuideValidator().validate(empty))
    }

    func testValidatorRejectsArrestWithoutAmiodarone() {
        let entry = AdultMedicationEntry(
            name: "Testmed", dose: "1 mg", ml: nil, notes: "", route: "IV", source: "A01 Test"
        )
        let document = AdultGuideDocument(
            title: "Test",
            source: "Test",
            medications: [entry],
            arrest: AdultArrest(
                framework: "Test",
                defibJoules: "360J",
                defibNote: "",
                medications: [
                    AdultArrestMedication(name: "Epinephrine (0.1 mg/ml)", dose: "1 mg", ml: nil, notes: "", route: "IV/IO"),
                ]
            )
        )
        XCTAssertThrowsError(try AdultGuideValidator().validate(document)) { error in
            XCTAssertEqual(error as? AdultGuideValidationError, .missingArrestMedication("Amiodarone"))
        }
    }

    // MARK: - Grouping and list order

    func testCatalogHasThe21MedicationsSortedAZ() throws {
        let store = try makeLoadedStore()
        XCTAssertEqual(store.groups.map(\.baseName), [
            "Adenosine",
            "Albuterol",
            "Amiodarone",
            "Atropine",
            "Calcium Chloride",
            "Cyanokit (Hydroxocobalamin)",
            "D-10",
            "Diphenhydramine",
            "Epinephrine (0.1 mg/ml)",
            "Epinephrine (1 mg/ml)",
            "Fentanyl",
            "Glucagon",
            "Ketamine",
            "Midazolam",
            "Naloxone",
            "Nitroglycerin",
            "Ondansetron",
            "Oral Glucose",
            "Push Dose Epi",
            "Sodium Bicarbonate",
            "TXA",
        ])
    }

    func testCatalogExcludesKyleDeletedMedications() throws {
        let store = try makeLoadedStore()
        let names = store.groups.map(\.baseName)
        for deleted in ["Acetaminophen", "Aspirin", "Buprenorphine", "Normal Saline"] {
            XCTAssertFalse(names.contains(deleted), "\(deleted) must not be listed")
        }
        XCTAssertFalse(names.contains { $0.contains("Auto-Injector") })
        XCTAssertFalse(names.contains { $0 == "Oxygen" || $0 == "Supplemental Oxygen" || $0 == "Fluids" })
    }

    func testEpinephrineGroupsCarryRatioDisplayLabels() throws {
        let store = try makeLoadedStore()
        let displayNames = store.groups.map(\.displayName)
        XCTAssertTrue(displayNames.contains("Epinephrine (0.1 mg/ml) 1:10,000"))
        XCTAssertTrue(displayNames.contains("Epinephrine (1 mg/ml) 1:1,000"))
    }

    func testDisplayNameHelperCoversPediatricSpellings() {
        XCTAssertEqual(
            MedicationDisplayName.displayName(forMedicationName: "Epinephrine 0.1 mg/ml"),
            "Epinephrine 0.1 mg/ml 1:10,000"
        )
        XCTAssertEqual(
            MedicationDisplayName.displayName(forMedicationName: "Epinephrine 1 mg/ml"),
            "Epinephrine 1 mg/ml 1:1,000"
        )
        XCTAssertEqual(
            MedicationDisplayName.displayName(forMedicationName: "Amiodarone"),
            "Amiodarone"
        )
    }

    // MARK: - Section orders (Kyle, 2026-12-03)

    func testAtropineSectionsBradycardiaFirst() throws {
        let store = try makeLoadedStore()
        let atropine = try XCTUnwrap(store.groups.first { $0.baseName == "Atropine" })
        XCTAssertEqual(
            atropine.sections.map(\.title),
            ["Bradycardia", "Overdose / Toxic Ingestion"]
        )
    }

    func testAlbuterolSectionsShortnessOfBreathFirst() throws {
        let store = try makeLoadedStore()
        let albuterol = try XCTUnwrap(store.groups.first { $0.baseName == "Albuterol" })
        XCTAssertEqual(
            albuterol.sections.map(\.title),
            ["Shortness of Breath", "Allergic Reaction / Anaphylaxis", "Hyperkalemia", "Crush Injury"]
        )
    }

    func testMidazolamSectionsWithCombinedCardioversion() throws {
        let store = try makeLoadedStore()
        let midazolam = try XCTUnwrap(store.groups.first { $0.baseName == "Midazolam" })
        XCTAssertEqual(
            midazolam.sections.map(\.title),
            ["Seizure", "Behavioral", "Synchronized Cardioversion", "Adult Airway"]
        )
        let cardioversion = midazolam.sections[2]
        XCTAssertEqual(cardioversion.blocks.count, 2)
        XCTAssertTrue(cardioversion.blocks[0].sourceHeader.contains("AC05"))
        XCTAssertTrue(cardioversion.blocks[1].sourceHeader.contains("AC06"))
    }

    func testAdenosineHasLabeledFirstAndSecondDoseBlocks() throws {
        let store = try makeLoadedStore()
        let adenosine = try XCTUnwrap(store.groups.first { $0.baseName == "Adenosine" })
        XCTAssertEqual(adenosine.sections.count, 1)
        XCTAssertEqual(adenosine.sections[0].title, "Tachycardia")
        let blocks = adenosine.sections[0].blocks
        XCTAssertEqual(blocks.count, 2)
        XCTAssertEqual(blocks[0].doseLabel, "1st dose")
        XCTAssertEqual(blocks[0].dose, "6 mg")
        XCTAssertEqual(blocks[1].doseLabel, "2nd dose")
        XCTAssertEqual(blocks[1].dose, "12 mg")
        XCTAssertEqual(blocks[1].recordDoseText, "12 mg (2nd dose)")
    }

    // MARK: - mL hero only when printed

    func testMLPresentOnlyWhereTheProtocolPrintsIt() throws {
        let store = try makeLoadedStore()
        let d10 = try XCTUnwrap(store.groups.first { $0.baseName == "D-10" })
        XCTAssertEqual(d10.sections[0].blocks[0].ml, "100 ml")

        let ketamine = try XCTUnwrap(store.groups.first { $0.baseName == "Ketamine" })
        XCTAssertEqual(
            ketamine.sections[0].blocks[0].ml,
            "50–69 kg: 0.3 ml; 70–89 kg: 0.4 ml; 90+ kg: 0.6 ml"
        )

        let adenosine = try XCTUnwrap(store.groups.first { $0.baseName == "Adenosine" })
        XCTAssertNil(adenosine.sections[0].blocks[0].ml)
        XCTAssertNil(adenosine.sections[0].blocks[1].ml)
    }

    // MARK: - Arrest plan

    func testArrestPlanOrderDefibAndAmiodaroneOptions() throws {
        let store = try makeLoadedStore()
        let plan = try XCTUnwrap(store.arrestPlan)

        XCTAssertEqual(plan.preDefib.map(\.name), ["Epinephrine (0.1 mg/ml)", "Amiodarone"])
        XCTAssertEqual(plan.preDefib[0].displayName, "Epinephrine (0.1 mg/ml) 1:10,000")
        XCTAssertEqual(plan.defibJoules, "360J")
        XCTAssertEqual(plan.postDefib.map(\.name), ["Calcium Chloride", "Sodium Bicarbonate"])

        let amiodarone = plan.preDefib[1]
        XCTAssertEqual(amiodarone.options.count, 2)
        XCTAssertEqual(amiodarone.options[0].dose, "300 mg")
        XCTAssertEqual(amiodarone.options[0].doseLabel, "1st dose")
        XCTAssertEqual(amiodarone.options[0].recordDoseText, "300 mg (1st dose)")
        XCTAssertEqual(amiodarone.options[1].dose, "150 mg")
        XCTAssertEqual(amiodarone.options[1].doseLabel, "2nd dose")
        XCTAssertEqual(amiodarone.options[1].recordDoseText, "150 mg (2nd dose)")

        let epinephrine = plan.preDefib[0]
        XCTAssertEqual(epinephrine.options.count, 1)
        XCTAssertEqual(epinephrine.options[0].dose, "1 mg")
    }

    // MARK: - Notes rule (Kyle, 2026-12-03)

    func testNoLoadedNoteStatesAMissingConcentration() throws {
        let store = try makeLoadedStore()
        let allNotes = store.document.medications.map(\.notes)
            + store.document.arrest.medications.map(\.notes)
        for notes in allNotes {
            XCTAssertFalse(notes.contains("No concentration stated"), notes)
            XCTAssertFalse(notes.contains("no concentration is stated"), notes)
            XCTAssertFalse(notes.contains("no concentration stated on this sheet"), notes)
            XCTAssertFalse(notes.contains("no other concentration stated"), notes)
            XCTAssertFalse(notes.contains("Concentration not stated"), notes)
        }
    }

    func testNotesStatingRealConcentrationsSurvive() throws {
        let store = try makeLoadedStore()
        let ketamine = try XCTUnwrap(store.document.medications.first { $0.name == "Ketamine" })
        XCTAssertTrue(ketamine.notes.contains("Concentration as printed: 500 mg/10 ml = 50 mg/ml"))

        let rosc = try XCTUnwrap(
            store.document.medications.first { $0.name == "Push Dose Epi — Post Resuscitation (ROSC)" }
        )
        XCTAssertTrue(rosc.notes.contains("Concentration as printed: 10 mcg/ml"))
    }

    func testSanitizerTrimsEmbeddedClauses() {
        XCTAssertEqual(
            AdultNotesSanitizer.cleaned(
                "Sheet prints only \"TXA\"; the name is not spelled out and no concentration is stated. Only if estimated blood loss > 500 ml AND initial SBP < 90."
            ),
            "Sheet prints only \"TXA\"; the name is not spelled out. Only if estimated blood loss > 500 ml AND initial SBP < 90."
        )
        XCTAssertEqual(
            AdultNotesSanitizer.cleaned(
                "Every 3 minutes; titrate to a BP > 90. Concentration not stated in that box (printed only as \"10 mcg (1 ml)\"); no mixing instructions printed on this sheet."
            ),
            "Every 3 minutes; titrate to a BP > 90. No mixing instructions printed on this sheet."
        )
        XCTAssertEqual(
            AdultNotesSanitizer.cleaned(
                "Printed as \"Push Dose Epi\"; no concentration stated on this sheet. Every 3 min; titrate to SBP > 90."
            ),
            "Printed as \"Push Dose Epi\". Every 3 min; titrate to SBP > 90."
        )
    }

    func testSanitizerRemovesStandaloneSentences() throws {
        let store = try makeLoadedStore()
        let d10 = try XCTUnwrap(store.document.medications.first { $0.name.hasPrefix("D-10") })
        XCTAssertTrue(d10.notes.hasSuffix("Printed as \"D-10\"."), d10.notes)

        let oralGlucose = try XCTUnwrap(store.document.medications.first { $0.name == "Oral Glucose" })
        XCTAssertEqual(oralGlucose.notes, "Only if BGL ≤ 60 AND able to follow commands.")
    }
}
