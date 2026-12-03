//
//  GuideValidatorTests.swift
//  PediDosingTests
//
//  Decoding cases for the guide models (Task 1.1) and structural
//  validator cases (Task 1.3), per the implementation plan.
//  All data is the synthetic FIXTURE-0 fixture — no clinical values.
//

import XCTest
@testable import PediDosing

final class GuideValidatorTests: XCTestCase {

    private func loadFixture() throws -> GuideDocument {
        let bundle = Bundle(for: GuideValidatorTests.self)
        let url = try XCTUnwrap(bundle.url(forResource: "guide-fixture", withExtension: "json"))
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(GuideDocument.self, from: data)
    }

    func testGuideDocumentDecodesFixture() throws {
        let guide = try loadFixture()

        XCTAssertEqual(guide.guideVersion, "FIXTURE-0")
        XCTAssertEqual(guide.guideDate, "1970-01-01")

        XCTAssertEqual(guide.colors.count, 3)
        XCTAssertEqual(guide.colors[0].colorName, "Testred")
        XCTAssertEqual(guide.colors[0].minWeightKg, 1.0)
        XCTAssertEqual(guide.colors[0].maxWeightKg, 2.0)
        XCTAssertEqual(guide.colors[0].representativeWeightKg, 1.5)
        XCTAssertEqual(guide.colors[2].colorName, "Testgreen")

        XCTAssertEqual(guide.medications.count, 2)
        let testmed = guide.medications[0]
        XCTAssertEqual(testmed.name, "Testmed")
        XCTAssertEqual(testmed.indication, "Testing")
        XCTAssertEqual(testmed.concentration, "1 mg/mL (fake)")
        XCTAssertEqual(testmed.doses.count, 3)
        XCTAssertEqual(testmed.doses[0].colorName, "Testred")
        XCTAssertEqual(testmed.doses[0].doseText, "10 mg (fake)")
        XCTAssertEqual(testmed.doses[0].volumeText, "10 mL (fake)")
        XCTAssertFalse(testmed.doses[0].isCardiacArrest)
        XCTAssertTrue(testmed.doses[1].isCardiacArrest)
        XCTAssertNil(testmed.doses[2].volumeText)
        XCTAssertEqual(testmed.notes, "Fixture note: not a real medication.")
        XCTAssertNil(guide.medications[1].notes)

        XCTAssertEqual(guide.defib.count, 2)
        XCTAssertEqual(guide.defib[0].colorName, "Testred")
        XCTAssertEqual(guide.defib[0].firstShockText, "2 J (fake)")
        XCTAssertEqual(guide.defib[0].subsequentShockText, "4 J (fake)")
    }
}
