//
//  AdultGuideValidator.swift
//  PediDosing
//
//  Structural validation of a decoded adult guide document
//  (Phase 9). Structure and internal consistency only — never
//  clinical plausibility. Mirrors GuideValidator's role for the
//  pediatric guide.
//

import Foundation

enum AdultGuideValidationError: Error, Equatable {
    case missingTitle
    case emptyMedications
    case emptyEntryField(name: String)
    case duplicateEntry(String)
    case missingArrestField
    case missingArrestMedication(String)
}

struct AdultGuideValidator {

    func validate(_ document: AdultGuideDocument) throws {
        guard !document.title.isEmpty, !document.source.isEmpty else {
            throw AdultGuideValidationError.missingTitle
        }
        guard !document.medications.isEmpty else {
            throw AdultGuideValidationError.emptyMedications
        }

        var seen = Set<String>()
        for entry in document.medications {
            guard !entry.name.isEmpty, !entry.dose.isEmpty, !entry.source.isEmpty else {
                throw AdultGuideValidationError.emptyEntryField(name: entry.name)
            }
            let key = "\(entry.name)|\(entry.source)"
            guard seen.insert(key).inserted else {
                throw AdultGuideValidationError.duplicateEntry(key)
            }
        }

        guard !document.arrest.defibJoules.isEmpty, !document.arrest.framework.isEmpty else {
            throw AdultGuideValidationError.missingArrestField
        }
        let arrestNames = document.arrest.medications.map(\.name)
        guard arrestNames.contains(where: { $0.contains("Epinephrine") }) else {
            throw AdultGuideValidationError.missingArrestMedication("Epinephrine")
        }
        guard arrestNames.contains("Amiodarone") else {
            throw AdultGuideValidationError.missingArrestMedication("Amiodarone")
        }
    }
}
