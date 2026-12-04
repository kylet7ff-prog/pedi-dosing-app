//
//  AdultMedicationDetailView.swift
//  PediDosing
//
//  One adult medication (Phase 9, Kyle 2026-12-03): the steel
//  header carries the medication's display name; below it, one
//  labeled section per protocol the medication is given under.
//  Each section shows the protocol source line, then its dose
//  blocks — the dose as printed, the mL draw-up hero only when
//  the protocol itself prints a volume, the route line (routes
//  only), the full notes, and a RECORD button per block (adult
//  Adenosine's 6 mg "1st dose" and 12 mg "2nd dose" record
//  separately). Records log under the band name "Adult", like
//  the previews. All display text comes from the guide data,
//  never computed by the app.
//

import SwiftUI

struct AdultMedicationDetailView: View {

    let group: AdultMedicationGroup

    @Environment(LogStore.self) private var logStore
    @State private var lastRecordedAt: Date?

    var body: some View {
        VStack(spacing: 0) {
            medicationHeader

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let lastRecordedAt {
                        Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.ink)
                            .accessibilityIdentifier("recordConfirmation")
                    }
                    ForEach(Array(group.sections.enumerated()), id: \.offset) { _, section in
                        sectionView(section)
                    }
                }
                .padding()
                .frame(maxWidth: 800, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Theme.paper)
        .navigationTitle(group.displayName)
    }

    /// The steel header block: the medication's display name,
    /// pinned above the scrolling content — the adult equivalent
    /// of the pediatric medication page's band-color header.
    private var medicationHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(group.displayName)
                .font(Theme.Typography.screenTitle)
                .foregroundStyle(.white)
            Text("Adult")
                .font(Theme.Typography.secondary)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.steel)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("adultMedicationDetailHeader")
        .accessibilityLabel("\(group.displayName), Adult")
    }

    // MARK: - Sections and blocks

    private func sectionView(_ section: AdultMedicationSection) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(section.title)
                .font(Theme.Typography.sectionTitle)
                .textCase(.uppercase)
                .foregroundStyle(Theme.accentText)
            ForEach(Array(section.blocks.enumerated()), id: \.offset) { _, block in
                blockView(block, sectionTitle: section.title)
            }
        }
    }

    private func blockView(_ block: AdultDoseBlock, sectionTitle: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(block.sourceHeader)
                .font(Theme.Typography.secondary)
                .foregroundStyle(Theme.muted)
            if let doseLabel = block.doseLabel {
                Text(doseLabel)
                    .font(Theme.Typography.rowTitle)
                    .foregroundStyle(Theme.ink)
            }
            if let volumeText = block.ml {
                // The draw-up volume hero — shown only when the
                // protocol itself prints a volume for this entry.
                VStack(alignment: .leading, spacing: 4) {
                    Text("Draw up")
                        .font(Theme.Typography.sectionTitle)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.maroon)
                    Text(volumeText)
                        .font(Theme.Typography.volumeHero)
                        .foregroundStyle(Theme.ink)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.volumeHeroBackground, in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.maroon, lineWidth: 2)
                }
            }
            Text(block.dose)
                .font(Theme.Typography.dose)
                .foregroundStyle(Theme.ink)
            if let route = block.route, route != "Not stated" {
                // Routes only, no explanation (Kyle's rule); an
                // entry whose sheet states no route shows none.
                Text("Route: \(route)")
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.muted)
            }
            if !block.notes.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Guide notes")
                        .font(Theme.Typography.sectionTitle)
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.accentText)
                    Text(block.notes)
                        .font(Theme.Typography.body)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.notesBackground, in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.gold, lineWidth: 1.5)
                }
            }
            recordButton(for: block, sectionTitle: sectionTitle)
        }
    }

    // MARK: - Recording

    /// Records one protocol block's dose against the current
    /// call, under the band name "Adult". One tap is one record,
    /// with no confirmation dialog; a failed write shows no
    /// confirmation.
    private func recordButton(for block: AdultDoseBlock, sectionTitle: String) -> some View {
        Button("RECORD") {
            if logStore.currentLog == nil {
                logStore.startNewCall()
            }
            let record = InterventionRecord(
                id: UUID(),
                timestamp: Date(),
                kind: .medication,
                colorName: "Adult",
                medicationName: group.displayName,
                doseText: block.recordDoseText,
                volumeText: block.ml,
                joulesText: nil
            )
            do {
                try logStore.append(record)
                lastRecordedAt = record.timestamp
            } catch {
                // No confirmation is shown; see the note above.
            }
        }
        .buttonStyle(.plain)
        .font(Theme.Typography.recordButton)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityIdentifier("recordDoseButton")
        .accessibilityLabel("Record \(group.displayName), \(sectionTitle)")
    }
}
