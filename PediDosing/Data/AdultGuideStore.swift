//
//  AdultGuideStore.swift
//  PediDosing
//
//  Owns the adult dosing guide (Phase 9): loads the bundled
//  adult-guide-bundled.json — the verified adult extraction,
//  dropped in as-is — validates it, and exposes the presentation
//  catalog the adult screens render. Bundled and offline, like
//  the pediatric guide; there is no update channel for it (the
//  pediatric GuideUpdateService covers the pediatric guide only).
//
//  Notes pass through AdultNotesSanitizer at load (Kyle's rule,
//  2026-12-03): statements that no concentration is on the sheet
//  are removed from the displayed notes; the bundled file itself
//  is never modified.
//

import Foundation
import Observation

@Observable
final class AdultGuideStore {

    private(set) var document: AdultGuideDocument
    private(set) var groups: [AdultMedicationGroup] = []
    private(set) var arrestPlan: AdultArrestPlan?

    private let bundle: Bundle
    private let validator = AdultGuideValidator()

    init(bundle: Bundle = .main) {
        self.bundle = bundle
        // Placeholder until loadBundled() runs; never a valid guide.
        self.document = AdultGuideDocument(
            title: "",
            source: "",
            medications: [],
            arrest: AdultArrest(framework: "", defibJoules: "", defibNote: "", medications: [])
        )
    }

    func loadBundled() throws {
        guard let url = bundle.url(forResource: "adult-guide-bundled", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(AdultGuideDocument.self, from: data)
        try validator.validate(decoded)
        let sanitized = Self.sanitized(decoded)
        document = sanitized
        groups = AdultMedicationCatalog.groups(from: sanitized)
        arrestPlan = AdultMedicationCatalog.arrestPlan(from: sanitized.arrest)
    }

    /// The document with Kyle's notes rule applied to every notes
    /// field — medication entries and arrest medications alike.
    private static func sanitized(_ document: AdultGuideDocument) -> AdultGuideDocument {
        let medications = document.medications.map { entry in
            AdultMedicationEntry(
                name: entry.name,
                dose: entry.dose,
                ml: entry.ml,
                notes: AdultNotesSanitizer.cleaned(entry.notes),
                route: entry.route,
                source: entry.source
            )
        }
        let arrestMedications = document.arrest.medications.map { medication in
            AdultArrestMedication(
                name: medication.name,
                dose: medication.dose,
                ml: medication.ml,
                notes: AdultNotesSanitizer.cleaned(medication.notes),
                route: medication.route
            )
        }
        return AdultGuideDocument(
            title: document.title,
            source: document.source,
            medications: medications,
            arrest: AdultArrest(
                framework: document.arrest.framework,
                defibJoules: document.arrest.defibJoules,
                defibNote: document.arrest.defibNote,
                medications: arrestMedications
            )
        )
    }
}
