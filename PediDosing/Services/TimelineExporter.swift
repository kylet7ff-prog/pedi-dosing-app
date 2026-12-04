//
//  TimelineExporter.swift
//  PediDosing
//
//  Builds the human-readable plain-text timeline of one call log
//  (Task 5.3) — the share fallback if a standalone NEMSIS XML import
//  is not accepted (Task 5.2 gate, still open): a medic or charting
//  staff can read it, or copy from it, into the PCR by hand. One
//  line per record, in time order:
//
//    HH:mm:ss — <medication> <dose> (<volume>)
//    HH:mm:ss — Defibrillation <joules>
//
//  Times are wall-clock in the agency's local timezone, matching
//  what the crew saw on the device when they recorded.
//

import Foundation

struct TimelineExporter {

    func text(for log: CallLog) -> String {
        log.records
            .sorted { $0.timestamp < $1.timestamp }
            .map(line(for:))
            .joined(separator: "\n")
    }

    private func line(for record: InterventionRecord) -> String {
        let time = Self.timeFormatter.string(from: record.timestamp)
        switch record.kind {
        case .medication:
            var line = "\(time) — \(record.medicationName ?? "Medication") \(record.doseText)"
            if let volumeText = record.volumeText {
                line += " (\(volumeText))"
            }
            return line
        case .defibrillation:
            if let joulesText = record.joulesText {
                return "\(time) — Defibrillation \(joulesText)"
            }
            return "\(time) — Defibrillation"
        }
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? .current
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()
}
