//
//  TimelineExporterTests.swift
//  PediDosingTests
//
//  Plain-text timeline export cases (Task 5.3): one line per record
//  in time order — the readable fallback if a standalone NEMSIS XML
//  import is not accepted (Task 5.2 gate). Times are HH:mm:ss in the
//  agency's timezone. All data is synthetic — invented medication
//  names and "(fake)" dose text, no clinical values.
//

import XCTest
@testable import PediDosing

final class TimelineExporterTests: XCTestCase {

    private let exporter = TimelineExporter()

    /// 1_700_000_000 is 2023-11-14T22:13:20Z — 14:13:20 in
    /// America/Los_Angeles.
    private let base = Date(timeIntervalSince1970: 1_700_000_000)

    private func medicationRecord(
        at offset: TimeInterval,
        name: String,
        dose: String,
        volume: String?
    ) -> InterventionRecord {
        InterventionRecord(
            id: UUID(),
            timestamp: base.addingTimeInterval(offset),
            kind: .medication,
            colorName: "Testred",
            medicationName: name,
            doseText: dose,
            volumeText: volume,
            joulesText: nil
        )
    }

    func testTimelineTextFormatsRecordsInOrder() throws {
        // Records deliberately stored out of order: the timeline is
        // chronological regardless of storage order.
        let later = medicationRecord(at: 65, name: "Testdrug", dose: "5 mg (fake)", volume: nil)
        let earlier = medicationRecord(at: 0, name: "Testmed", dose: "10 mg (fake)", volume: "10 mL (fake)")
        let shock = InterventionRecord(
            id: UUID(),
            timestamp: base.addingTimeInterval(30),
            kind: .defibrillation,
            colorName: "Testred",
            medicationName: nil,
            doseText: "",
            volumeText: nil,
            joulesText: "2 J (fake)"
        )
        let log = CallLog(id: UUID(), startedAt: base, records: [later, shock, earlier])

        let text = exporter.text(for: log)

        XCTAssertEqual(text, """
            14:13:20 — Testmed 10 mg (fake) (10 mL (fake))
            14:13:50 — Defibrillation 2 J (fake)
            14:14:25 — Testdrug 5 mg (fake)
            """)
    }

    // Extra (beyond the plan's named test): an empty call exports as
    // empty text — no header, no placeholder lines.
    func testTimelineTextForEmptyLogIsEmpty() throws {
        let log = CallLog(id: UUID(), startedAt: base, records: [])

        XCTAssertEqual(exporter.text(for: log), "")
    }
}
