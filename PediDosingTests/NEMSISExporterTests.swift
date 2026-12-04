//
//  NEMSISExporterTests.swift
//  PediDosingTests
//
//  NEMSIS 3.5 XML export cases (Task 5.1): structure and field
//  mapping for a synthetic log, per pedi-dosing-guide/
//  defib-nemsis-crosscheck.md §4. All data is synthetic — invented
//  medication names and "(fake)" dose text, no clinical values.
//  Whether ImageTrend accepts this file is the Task 5.2 gate; these
//  tests pin the exporter's current output, including the interim
//  joules representation, so the open question stays visible.
//

import XCTest
@testable import PediDosing

final class NEMSISExporterTests: XCTestCase {

    private let exporter = NEMSISExporter()

    /// Fixed instant: 1_700_000_000 is 2023-11-14T22:13:20Z, which is
    /// 14:13:20 in America/Los_Angeles (UTC-8 in November).
    private let timestamp = Date(timeIntervalSince1970: 1_700_000_000)

    private func makeMedicationRecord() -> InterventionRecord {
        InterventionRecord(
            id: UUID(),
            timestamp: timestamp,
            kind: .medication,
            colorName: "Testred",
            medicationName: "Testmed",
            doseText: "10 mg (fake)",
            volumeText: "10 mL (fake)",
            joulesText: nil
        )
    }

    private func makeDefibRecord() -> InterventionRecord {
        InterventionRecord(
            id: UUID(),
            timestamp: timestamp.addingTimeInterval(120),
            kind: .defibrillation,
            colorName: "Testred",
            medicationName: nil,
            doseText: "",
            volumeText: nil,
            joulesText: "2 J (fake)"
        )
    }

    private func makeLog(records: [InterventionRecord]) -> CallLog {
        CallLog(id: UUID(), startedAt: timestamp.addingTimeInterval(-600), records: records)
    }

    func testExporterEmitsWellFormedXML() throws {
        let log = makeLog(records: [makeMedicationRecord(), makeDefibRecord()])

        let xml = exporter.xml(for: log)

        let parser = XMLParser(data: Data(xml.utf8))
        let recorder = StructureRecorder()
        parser.delegate = recorder
        XCTAssertTrue(
            parser.parse(),
            "exporter output must be well-formed XML: \(parser.parserError?.localizedDescription ?? "unknown parse error")"
        )
        XCTAssertEqual(recorder.rootElement, "EMSDataSet")
        XCTAssertTrue(recorder.elements.contains("eMedications"))
        XCTAssertTrue(recorder.elements.contains("eProcedures"))
        XCTAssertTrue(recorder.elements.contains("eProtocols"))
    }

    func testMedicationRecordMapsToEMedications() throws {
        let log = makeLog(records: [makeMedicationRecord()])

        let xml = exporter.xml(for: log)

        XCTAssertTrue(xml.contains("<eMedications>"))
        // eMedications.01 — when the medication was administered.
        XCTAssertTrue(xml.contains("<eMedications.01>2023-11-14T14:13:20-08:00</eMedications.01>"))
        // eMedications.03 — the medication given, exactly as recorded.
        // (The NEMSIS coded value replaces this only when the lookup
        // table has an entry from the verified guide — Phase 7.)
        XCTAssertTrue(xml.contains("<eMedications.03>Testmed</eMedications.03>"))
        // eMedications.05 / .06 — dosage and units, split from the
        // recorded dose text.
        XCTAssertTrue(xml.contains("<eMedications.05>10</eMedications.05>"))
        XCTAssertTrue(xml.contains("<eMedications.06>mg</eMedications.06>"))
        // A medication-only log has no procedure group.
        XCTAssertFalse(xml.contains("<eProcedures>"))
    }

    func testDefibRecordMapsToEProcedures() throws {
        let log = makeLog(records: [makeDefibRecord()])

        let xml = exporter.xml(for: log)

        XCTAssertTrue(xml.contains("<eProcedures>"))
        // eProcedures.01 — when the shock was delivered.
        XCTAssertTrue(xml.contains("<eProcedures.01>2023-11-14T14:15:20-08:00</eProcedures.01>"))
        // eProcedures.03 — the procedure performed.
        XCTAssertTrue(xml.contains("<eProcedures.03>Defibrillation</eProcedures.03>"))
        // Joules: representation NOT decided (crosscheck §4; Task 5.2
        // gate). Until then the energy rides in the procedure comment
        // — this assertion pins exactly that interim behavior.
        XCTAssertTrue(xml.contains("Joules delivered: 2 J (fake)"))
        // A defib-only log has no medication group.
        XCTAssertFalse(xml.contains("<eMedications>"))
    }

    func testTimestampsAreISO8601WithTimezone() throws {
        let log = makeLog(records: [makeMedicationRecord(), makeDefibRecord()])

        let xml = exporter.xml(for: log)

        let pattern = #"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}"#
        let matches = try NSRegularExpression(pattern: pattern)
            .matches(in: xml, range: NSRange(xml.startIndex..., in: xml))
        // One timestamp per record (one medication, one shock).
        XCTAssertEqual(matches.count, 2)
        // The offset is America/Los_Angeles in November — never a
        // bare "Z" and never an offset-less local time.
        XCTAssertTrue(xml.contains("-08:00"))
        XCTAssertFalse(xml.contains("T22:13:20Z"))
    }
}

/// Records the element names an XMLParser encounters, in order.
private final class StructureRecorder: NSObject, XMLParserDelegate {

    private(set) var rootElement: String?
    private(set) var elements: [String] = []

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String]
    ) {
        if rootElement == nil {
            rootElement = elementName
        }
        elements.append(elementName)
    }
}
