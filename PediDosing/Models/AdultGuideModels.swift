//
//  AdultGuideModels.swift
//  PediDosing
//
//  Codable types for the adult dosing guide document (Phase 9,
//  Kyle 2026-12-04): the bundled adult-dosing-guide.json, dropped
//  in as-is from the verified extraction
//  (~/workspace/spa-ios-app/adult-dosing-guide/). Dose and volume
//  are display text copied verbatim from the county protocols —
//  never numbers the app computes. The JSON also carries
//  cardioversion, the FP09 script, and the no-dose protocol list;
//  Codable ignores those keys — the adult arrest view shows no
//  cardioversion and no script (Kyle, 2026-12-03).
//
//  Below the document types sits the presentation catalog: the
//  grouping and ordering the adult screens render, built purely
//  from the document so it is unit-testable without any view.
//

import Foundation

struct AdultGuideDocument: Codable, Equatable {
    let title: String
    let source: String
    let medications: [AdultMedicationEntry]
    let arrest: AdultArrest
}

/// One medication under one protocol, exactly as extracted: the
/// name carries its protocol context after an em dash
/// ("Midazolam — Seizure") when the extraction gave it one.
struct AdultMedicationEntry: Codable, Equatable {
    let name: String
    let dose: String
    let ml: String?
    let notes: String
    let route: String?
    let source: String
}

struct AdultArrest: Codable, Equatable {
    let framework: String
    let defibJoules: String
    let defibNote: String
    let medications: [AdultArrestMedication]
}

struct AdultArrestMedication: Codable, Equatable {
    let name: String
    let dose: String
    let ml: String?
    let notes: String
    let route: String?
}

// MARK: - Presentation catalog

/// One displayable dose block on an adult medication page: a
/// protocol's dose for the medication, with its source header,
/// printed volume (nil when the protocol prints none — no mL hero
/// is shown then), route, and full notes.
struct AdultDoseBlock: Equatable {
    /// The entry's source line, e.g. "A16 Seizure · Eff. Jan 2026".
    let sourceHeader: String
    /// "1st dose" / "2nd dose" where a protocol's doses are labeled
    /// (adult Adenosine; Kyle, 2026-12-03). Nil elsewhere.
    let doseLabel: String?
    let dose: String
    let ml: String?
    let route: String?
    let notes: String

    /// The dose text written to the call log: the dose itself, with
    /// its label appended when it has one, so labeled doses log
    /// distinctly ("12 mg (2nd dose)").
    var recordDoseText: String {
        guard let doseLabel else { return dose }
        return "\(dose) (\(doseLabel))"
    }
}

/// One labeled section on an adult medication page — one protocol
/// the medication is given under. Most sections hold one dose
/// block; Midazolam's combined Synchronized Cardioversion section
/// holds two (Bradycardia, then Tachycardia).
struct AdultMedicationSection: Equatable {
    let title: String
    let blocks: [AdultDoseBlock]
}

/// One medication on the adult list: listed once, its page showing
/// one section per protocol (Kyle's structure, 2026-12-03).
struct AdultMedicationGroup: Equatable, Identifiable {
    /// The medication's name as printed in the data, before the
    /// em-dash protocol context.
    let baseName: String
    let sections: [AdultMedicationSection]

    var id: String { baseName }

    /// The name as shown on screen — the Epinephrine
    /// concentrations carry their ratio (MedicationDisplayName).
    var displayName: String {
        MedicationDisplayName.displayName(forMedicationName: baseName)
    }
}

/// One recordable dose on the adult arrest view. Amiodarone has
/// two — 300 mg "1st dose" and 150 mg "2nd dose", each with its
/// own record button, logging separately (Kyle, 2026-12-03).
struct AdultArrestDoseOption: Equatable {
    let doseLabel: String?
    let dose: String
    let ml: String?

    var recordDoseText: String {
        guard let doseLabel else { return dose }
        return "\(dose) (\(doseLabel))"
    }
}

/// One medication row on the adult arrest view.
struct AdultArrestMedicationRow: Equatable {
    /// The medication's name as printed in the arrest data.
    let name: String
    let route: String?
    let notes: String
    let options: [AdultArrestDoseOption]

    var displayName: String {
        MedicationDisplayName.displayName(forMedicationName: name)
    }
}

/// The adult arrest view's content in Kyle's order (2026-12-03):
/// Epinephrine, then Amiodarone, then the defibrillation joules
/// (no record button — shocks are recorded on the heart monitor),
/// then Calcium Chloride and Sodium Bicarbonate below the joules.
/// No cardioversion section, no FP09 script section.
struct AdultArrestPlan: Equatable {
    let preDefib: [AdultArrestMedicationRow]
    let defibJoules: String
    let defibNote: String
    let postDefib: [AdultArrestMedicationRow]
}

enum AdultMedicationCatalog {

    /// Groups the document's 44 entries into the 21 medications of
    /// the adult list, sorted A–Z by base name, each with its
    /// protocol sections in Kyle's order.
    static func groups(from document: AdultGuideDocument) -> [AdultMedicationGroup] {
        var entriesByBase: [String: [AdultMedicationEntry]] = [:]
        var baseOrder: [String] = []
        for entry in document.medications {
            let base = baseName(of: entry)
            if entriesByBase[base] == nil {
                baseOrder.append(base)
            }
            entriesByBase[base, default: []].append(entry)
        }
        return baseOrder
            .sorted()
            .map { base in
                AdultMedicationGroup(
                    baseName: base,
                    sections: sections(baseName: base, entries: entriesByBase[base] ?? [])
                )
            }
    }

    /// Builds the arrest plan from the document's arrest object.
    static func arrestPlan(from arrest: AdultArrest) -> AdultArrestPlan {
        func row(for medication: AdultArrestMedication) -> AdultArrestMedicationRow {
            let options: [AdultArrestDoseOption]
            if medication.name == "Amiodarone" {
                // Two given buttons (Kyle, 2026-12-03): the printed
                // 300 mg, and the 150 mg repeat the arrest notes
                // print ("may repeat 150 mg"; FP09: 150 mg at
                // 10–12 min) — each logs separately.
                options = [
                    AdultArrestDoseOption(doseLabel: "1st dose", dose: medication.dose, ml: medication.ml),
                    AdultArrestDoseOption(doseLabel: "2nd dose", dose: "150 mg", ml: nil),
                ]
            } else {
                options = [
                    AdultArrestDoseOption(doseLabel: nil, dose: medication.dose, ml: medication.ml),
                ]
            }
            return AdultArrestMedicationRow(
                name: medication.name,
                route: medication.route,
                notes: medication.notes,
                options: options
            )
        }

        let epinephrine = arrest.medications.first { $0.name.contains("Epinephrine") }
        let amiodarone = arrest.medications.first { $0.name == "Amiodarone" }
        let preDefib = [epinephrine, amiodarone].compactMap { $0.map(row(for:)) }
        let preDefibNames = Set(preDefib.map(\.name))
        let postDefib = arrest.medications
            .filter { !preDefibNames.contains($0.name) }
            .map(row(for:))

        return AdultArrestPlan(
            preDefib: preDefib,
            defibJoules: arrest.defibJoules,
            defibNote: arrest.defibNote,
            postDefib: postDefib
        )
    }

    // MARK: - Entry parsing

    /// The medication's own name: the entry name before the
    /// em-dash protocol context, or the whole name when the entry
    /// carries no context.
    static func baseName(of entry: AdultMedicationEntry) -> String {
        guard let range = entry.name.range(of: " — ") else { return entry.name }
        return String(entry.name[..<range.lowerBound])
    }

    /// The protocol context a section is labeled with: the entry
    /// name's em-dash suffix when it has one, otherwise the
    /// protocol title parsed from the source line
    /// ("AC06 Tachycardia · Eff. Jan 2023" → "Tachycardia").
    static func sectionTitle(of entry: AdultMedicationEntry) -> String {
        if let range = entry.name.range(of: " — ") {
            return String(entry.name[range.upperBound...])
        }
        return protocolTitle(fromSource: entry.source)
    }

    /// "A13a Suspected Opioid Overdose · Eff. Jan 2023" →
    /// "Suspected Opioid Overdose": drops the " · Eff. …" tail and
    /// the leading protocol code (A13a, AC06, T04, …).
    static func protocolTitle(fromSource source: String) -> String {
        var title = source.components(separatedBy: " · ").first ?? source
        if let space = title.firstIndex(of: " ") {
            let firstToken = String(title[..<space])
            let isCode = firstToken.range(
                of: #"^[A-Z]+\d+[a-z]?$"#,
                options: .regularExpression
            ) != nil
            if isCode {
                title = String(title[title.index(after: space)...])
            }
        }
        return title
    }

    // MARK: - Sections and ordering

    private static func sections(
        baseName: String,
        entries: [AdultMedicationEntry]
    ) -> [AdultMedicationSection] {
        if baseName == "Midazolam" {
            return midazolamSections(entries: entries)
        }

        var sections = entries.map { entry in
            AdultMedicationSection(
                title: sectionTitle(of: entry),
                blocks: [block(for: entry)]
            )
        }

        // Adult Adenosine (Kyle, 2026-12-03): the 6 mg block is
        // labeled "1st dose" and gains a separate 12 mg "2nd dose"
        // block with its own record button — the repeat the AC06
        // notes print ("May repeat 12 mg IV/IO").
        if baseName == "Adenosine", let first = entries.first, sections.count == 1 {
            let firstBlock = AdultDoseBlock(
                sourceHeader: first.source,
                doseLabel: "1st dose",
                dose: first.dose,
                ml: first.ml,
                route: first.route,
                notes: first.notes
            )
            let secondBlock = AdultDoseBlock(
                sourceHeader: first.source,
                doseLabel: "2nd dose",
                dose: "12 mg",
                ml: nil,
                route: first.route,
                notes: "May repeat 12 mg IV/IO."
            )
            sections = [
                AdultMedicationSection(title: sections[0].title, blocks: [firstBlock, secondBlock]),
            ]
        }

        if let order = sectionOrder[baseName] {
            sections.sort { lhs, rhs in
                (order.firstIndex(of: lhs.title) ?? order.count)
                    < (order.firstIndex(of: rhs.title) ?? order.count)
            }
        }
        return sections
    }

    /// Midazolam (Kyle, 2026-12-03): Seizure first, then
    /// Behavioral, then Bradycardia and Tachycardia combined under
    /// one "Synchronized Cardioversion" section (each keeping its
    /// own source header, dose block, notes, and record button),
    /// Airway last.
    private static func midazolamSections(
        entries: [AdultMedicationEntry]
    ) -> [AdultMedicationSection] {
        func entry(titled title: String) -> AdultMedicationEntry? {
            entries.first { sectionTitle(of: $0) == title }
        }
        var sections: [AdultMedicationSection] = []
        if let seizure = entry(titled: "Seizure") {
            sections.append(AdultMedicationSection(title: "Seizure", blocks: [block(for: seizure)]))
        }
        if let behavioral = entry(titled: "Behavioral") {
            sections.append(AdultMedicationSection(title: "Behavioral", blocks: [block(for: behavioral)]))
        }
        let cardioversionBlocks = ["Bradycardia", "Tachycardia"]
            .compactMap { entry(titled: $0) }
            .map { block(for: $0) }
        if !cardioversionBlocks.isEmpty {
            sections.append(
                AdultMedicationSection(title: "Synchronized Cardioversion", blocks: cardioversionBlocks)
            )
        }
        if let airway = entry(titled: "Adult Airway") {
            sections.append(AdultMedicationSection(title: "Adult Airway", blocks: [block(for: airway)]))
        }
        return sections
    }

    /// Kyle's per-medication section orders (2026-12-03). Any
    /// section not listed keeps the document's order, after the
    /// listed ones.
    private static let sectionOrder: [String: [String]] = [
        // Bradycardia first, ahead of Overdose / Toxic Ingestion.
        "Atropine": ["Bradycardia", "Overdose / Toxic Ingestion"],
        // Shortness of Breath first, then Allergic Reaction,
        // Hyperkalemia, Crush Injury.
        "Albuterol": [
            "Shortness of Breath",
            "Allergic Reaction / Anaphylaxis",
            "Hyperkalemia",
            "Crush Injury",
        ],
    ]

    private static func block(for entry: AdultMedicationEntry) -> AdultDoseBlock {
        AdultDoseBlock(
            sourceHeader: entry.source,
            doseLabel: nil,
            dose: entry.dose,
            ml: entry.ml,
            route: entry.route,
            notes: entry.notes
        )
    }
}
