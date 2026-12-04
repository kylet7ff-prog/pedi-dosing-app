//
//  MedicationDisplayName.swift
//  PediDosing
//
//  Display names for medications (Kyle, 2026-12-03, from the
//  preview copies): the Epinephrine concentrations display with
//  their ratio appended — "1:10,000" after the 0.1 mg/ml name,
//  "1:1,000" after the 1 mg/ml name. Display-only: the guide
//  data's own names are never renamed, so data lookups, ordering,
//  and exports keep the printed names. Exact match against both
//  spellings — the pediatric entries carry no parentheses, the
//  adult ones do.
//

import Foundation

enum MedicationDisplayName {

    private static let ratios: [String: String] = [
        "Epinephrine 0.1 mg/ml": "1:10,000",
        "Epinephrine (0.1 mg/ml)": "1:10,000",
        "Epinephrine 1 mg/ml": "1:1,000",
        "Epinephrine (1 mg/ml)": "1:1,000",
    ]

    /// The name as shown on screen: the guide's name, with the
    /// ratio appended for the two Epinephrine concentrations.
    static func displayName(forMedicationName name: String) -> String {
        guard let ratio = ratios[name] else { return name }
        return "\(name) \(ratio)"
    }
}
