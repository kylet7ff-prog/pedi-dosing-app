//
//  GuideValidator.swift
//  PediDosing
//
//  Structural validation of a decoded guide document (Task 1.3).
//  Structure and internal consistency only — never clinical plausibility.
//

import Foundation

enum GuideValidationError: Error, Equatable {
    case emptyColors
    case missingVersion
    case unknownColor(String)
    case duplicateColor(String)
}

struct GuideValidator {

    func validate(_ guide: GuideDocument) throws {
        guard !guide.colors.isEmpty else {
            throw GuideValidationError.emptyColors
        }
        guard !guide.guideVersion.isEmpty, !guide.guideDate.isEmpty else {
            throw GuideValidationError.missingVersion
        }

        var seen = Set<String>()
        for color in guide.colors {
            guard seen.insert(color.colorName).inserted else {
                throw GuideValidationError.duplicateColor(color.colorName)
            }
        }
        let knownColors = seen

        for medication in guide.medications {
            for dose in medication.doses where !knownColors.contains(dose.colorName) {
                throw GuideValidationError.unknownColor(dose.colorName)
            }
        }
        for setting in guide.defib where !knownColors.contains(setting.colorName) {
            throw GuideValidationError.unknownColor(setting.colorName)
        }
    }
}
