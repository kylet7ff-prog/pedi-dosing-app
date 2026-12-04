//
//  AdultCardiacArrestView.swift
//  PediDosing
//
//  The adult cardiac arrest view (Phase 9, Kyle 2026-12-03): the
//  shared arrest timer first, then Epinephrine, then Amiodarone
//  with TWO record buttons — 300 mg "1st dose" and 150 mg "2nd
//  dose", logging separately — then Defibrillation, a flat 360J
//  as printed in AC03, with NO record button (shocks are
//  automatically recorded on the heart monitor), then Calcium
//  Chloride and Sodium Bicarbonate below the joules. There is no
//  cardioversion section and no FP09 script section (Kyle deleted
//  both from the adult arrest view, 2026-12-03).
//

import SwiftUI

struct AdultCardiacArrestView: View {

    @Environment(AdultGuideStore.self) private var adultGuideStore
    @Environment(LogStore.self) private var logStore

    /// When the last intervention on this screen was recorded;
    /// drives the "Recorded HH:MM:SS" confirmation line. A failed
    /// save leaves it untouched.
    @State private var lastRecordedAt: Date?

    var body: some View {
        List {
            ArrestTimerSectionView()

            if let lastRecordedAt {
                Section {
                    Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                        .font(Theme.Typography.rowTitle)
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("recordConfirmation")
                }
            }

            if let plan = adultGuideStore.arrestPlan {
                Section {
                    ForEach(Array(plan.preDefib.enumerated()), id: \.offset) { _, row in
                        arrestRow(row)
                    }
                } header: {
                    Text("Cardiac Arrest Medications")
                        .font(Theme.Typography.sectionTitle)
                        .foregroundStyle(Theme.accentText)
                }

                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Defibrillation")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.goldLight)
                        Text(plan.defibJoules)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(.white)
                        // No record button (Kyle, 2026-12-03):
                        // shocks are automatically recorded on
                        // the heart monitor.
                        Text(plan.defibNote)
                            .font(Theme.Typography.body)
                            .foregroundStyle(.white)
                    }
                    .frame(minHeight: 56)
                    .listRowBackground(Theme.black)
                } header: {
                    Text("Defibrillation")
                        .font(Theme.Typography.sectionTitle)
                        .foregroundStyle(Theme.accentText)
                }

                Section {
                    ForEach(Array(plan.postDefib.enumerated()), id: \.offset) { _, row in
                        arrestRow(row)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .navigationTitle("Cardiac Arrest")
    }

    // MARK: - Rows

    private func arrestRow(_ row: AdultArrestMedicationRow) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(row.displayName)
                .font(Theme.Typography.rowTitle)
                .foregroundStyle(Theme.ink)
            ForEach(Array(row.options.enumerated()), id: \.offset) { _, option in
                VStack(alignment: .leading, spacing: 10) {
                    if let doseLabel = option.doseLabel {
                        Text(doseLabel)
                            .font(Theme.Typography.body)
                            .foregroundStyle(Theme.muted)
                    }
                    Text(option.dose)
                        .font(Theme.Typography.volume)
                        .foregroundStyle(Theme.ink)
                    if let volumeText = option.ml {
                        Text("Draw up \(volumeText)")
                            .font(Theme.Typography.body)
                            .foregroundStyle(Theme.muted)
                    }
                    recordButton(for: row, option: option)
                }
            }
            if !row.notes.isEmpty {
                Text(row.notes)
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.muted)
            }
            if let route = row.route {
                Text("Route: \(route)")
                    .font(Theme.Typography.body)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Recording

    /// Records one arrest dose option under the band name
    /// "Adult". Amiodarone's two options record as separate
    /// entries ("300 mg (1st dose)" / "150 mg (2nd dose)").
    private func recordButton(for row: AdultArrestMedicationRow, option: AdultArrestDoseOption) -> some View {
        Button("RECORD") {
            if logStore.currentLog == nil {
                logStore.startNewCall()
            }
            let record = InterventionRecord(
                id: UUID(),
                timestamp: Date(),
                kind: .medication,
                colorName: "Adult",
                medicationName: row.displayName,
                doseText: option.recordDoseText,
                volumeText: option.ml,
                joulesText: nil
            )
            do {
                try logStore.append(record)
                lastRecordedAt = record.timestamp
            } catch {
                // No confirmation is shown; a failed write never
                // interrupts the arrest flow.
            }
        }
        .buttonStyle(.plain)
        .font(Theme.Typography.recordButton)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityIdentifier("recordDoseButton")
        .accessibilityLabel("Record \(row.displayName) \(option.recordDoseText)")
    }
}
