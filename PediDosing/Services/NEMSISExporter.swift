//
//  NEMSISExporter.swift
//  PediDosing
//
//  Builds the NEMSIS 3.5 XML document for one call log (Task 5.1),
//  for import into ImageTrend PCR. Field mapping follows
//  pedi-dosing-guide/defib-nemsis-crosscheck.md §4:
//
//    medication record     → eMedications group
//      eMedications.01       administration timestamp (ISO 8601 + tz)
//      eMedications.03       medication given
//      eMedications.05       dosage
//      eMedications.06       dosage units
//    defibrillation record → eProcedures group
//      eProcedures.01        procedure timestamp (ISO 8601 + tz)
//      eProcedures.03        procedure performed
//    log context           → eProtocols.01; the call's PediTape
//                            color band rides in an XML comment.
//
//  Two things are deliberately NOT settled here — both are gated on
//  Task 5.2 (agency / ImageTrend confirmation, recorded in
//  docs/imagetrend-import-verification.md, still OPEN):
//    • Coded values. NEMSIS defines coded lists for eMedications.03
//      and eProcedures.03. The medication lookup table below is where
//      guide medication names map to coded values, and it stays
//      EMPTY until the verified guide lands (Phase 7) — no code
//      value is guessed here; names export exactly as recorded.
//    • Joules. NEMSIS has no obvious dedicated joules element
//      (crosscheck §4). `joulesEncoding` defaults to the procedure
//      comment field; Task 5.2's answer may switch it, and the
//      exporter tests pin the current behavior so the open question
//      stays visible in code, not hidden.
//

import Foundation

struct NEMSISExporter {

    /// How a defibrillation record's joules are represented in the
    /// XML. OPEN — pending Task 5.2. Until the agency / ImageTrend
    /// confirms a representation, joules go in the procedure comment
    /// field, never in an invented element.
    enum JoulesEncoding {
        case procedureComment
    }

    var joulesEncoding: JoulesEncoding = .procedureComment

    /// NEMSIS coded-value lookup for eMedications.03, keyed by the
    /// medication name exactly as the verified guide states it.
    /// EMPTY on purpose: entries are added only from the verified
    /// guide data (Phase 7). A name with no entry exports verbatim.
    private let medicationCodes: [String: String] = [:]

    init() {}

    func xml(for log: CallLog) -> String {
        var lines: [String] = []
        lines.append(#"<?xml version="1.0" encoding="UTF-8"?>"#)
        lines.append("<EMSDataSet>")
        lines.append("  <Header>")
        lines.append("    <PatientCareReport>")
        if let band = log.records.first?.colorName {
            lines.append("      <!-- PediTape color band: \(Self.escape(band)) -->")
        }
        lines.append("      <eProtocols>")
        lines.append("        <eProtocols.01>\(Self.protocolCode)</eProtocols.01>")
        lines.append("      </eProtocols>")
        for record in log.records where record.kind == .medication {
            lines.append(contentsOf: medicationGroup(for: record))
        }
        for record in log.records where record.kind == .defibrillation {
            lines.append(contentsOf: procedureGroup(for: record))
        }
        lines.append("    </PatientCareReport>")
        lines.append("  </Header>")
        lines.append("</EMSDataSet>")
        return lines.joined(separator: "\n")
    }

    // MARK: - Groups

    private func medicationGroup(for record: InterventionRecord) -> [String] {
        let dosage = Self.splitDosage(record.doseText)
        var lines = [
            "      <eMedications>",
            "        <eMedications.01>\(Self.iso8601(record.timestamp))</eMedications.01>",
            "        <eMedications.03>\(Self.escape(medicationCode(for: record)))</eMedications.03>",
        ]
        if let amount = dosage.amount {
            lines.append("        <eMedications.05>\(Self.escape(amount))</eMedications.05>")
        }
        if let units = dosage.units {
            lines.append("        <eMedications.06>\(Self.escape(units))</eMedications.06>")
        }
        lines.append("      </eMedications>")
        return lines
    }

    private func procedureGroup(for record: InterventionRecord) -> [String] {
        var lines = [
            "      <eProcedures>",
            "        <eProcedures.01>\(Self.iso8601(record.timestamp))</eProcedures.01>",
            "        <eProcedures.03>\(Self.defibrillationProcedure)</eProcedures.03>",
        ]
        switch joulesEncoding {
        case .procedureComment:
            if let joules = record.joulesText {
                lines.append("        <!-- Joules delivered: \(Self.escape(joules)) — representation pending Task 5.2 confirmation -->")
            }
        }
        lines.append("      </eProcedures>")
        return lines
    }

    // MARK: - Field helpers

    /// The value for eMedications.03: the NEMSIS coded value when the
    /// lookup table has one for the recorded name, otherwise the name
    /// exactly as recorded.
    private func medicationCode(for record: InterventionRecord) -> String {
        let name = record.medicationName ?? ""
        return medicationCodes[name] ?? name
    }

    /// Splits recorded dose text (e.g. "10 mg (fake)") into dosage
    /// amount and units for eMedications.05/.06: the amount is the
    /// leading numeric token, the units the token after it. Text that
    /// does not start with a number yields no split — the elements
    /// are omitted rather than filled with a guess.
    private static func splitDosage(_ doseText: String) -> (amount: String?, units: String?) {
        let tokens = doseText.split(separator: " ").map(String.init)
        guard let first = tokens.first, Double(first) != nil else {
            return (nil, nil)
        }
        return (first, tokens.count > 1 ? tokens[1] : nil)
    }

    /// ISO 8601 with timezone offset (e.g. 2023-11-14T14:13:20-08:00),
    /// in the agency's local timezone — NEMSIS timestamps carry the
    /// offset of where the care happened.
    private static func iso8601(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        return formatter.string(from: date)
    }

    private static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }

    /// Placeholder protocol reference for eProtocols.01 — the local
    /// protocol identifier is confirmed with the agency in Task 5.2;
    /// until then the element names the guide this app implements.
    private static let protocolCode = "Pediatric Dosing Guide"

    /// eProcedures.03 for a defibrillation record — the procedure
    /// name as recorded; its NEMSIS coded value is likewise confirmed
    /// in Task 5.2 (see header).
    private static let defibrillationProcedure = "Defibrillation"
}
