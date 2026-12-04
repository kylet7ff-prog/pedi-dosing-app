//
//  CardiacArrestView.swift
//  PediDosing
//
//  Cardiac arrest for one color (Task 3.5): the color's arrest
//  medications with dose and draw-up volume, then — only when the
//  guide carries defibrillation settings for the color — a
//  Defibrillation section with the first and subsequent shock texts.
//  No defib entry for the color means the section is omitted
//  entirely: placeholder joules are never shown. Medication record
//  buttons append the displayed dose with the exact tap time to the
//  current call log (Task 4.2); the shock record buttons do the same
//  for each displayed shock's joules text (Task 4.4), and exist only
//  where the Defibrillation section itself is shown. Colors and type
//  come from Theme (Task 6.1): the Defibrillation section is the
//  spec §6.4 dark panel — black rows, goldLight labels, white joules.
//  Task 6.2 brought every RECORD button on this screen to the
//  spec §6.2/§9.1 treatment: full width, 56 pt minimum, named
//  VoiceOver labels (spec §9.3).
//

import SwiftUI

struct CardiacArrestView: View {

    let color: ColorBand

    @Environment(GuideStore.self) private var guideStore
    @Environment(LogStore.self) private var logStore
    @State private var lastRecordedAt: Date?

    var body: some View {
        List {
            if let lastRecordedAt {
                Section {
                    Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                        .font(Theme.Typography.rowTitle)
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("recordConfirmation")
                }
            }
            Section {
                ForEach(arrestDoses, id: \.medication.name) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.medication.name)
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.ink)
                        Text(entry.dose.doseText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(Theme.ink)
                        if let volumeText = entry.dose.volumeText {
                            Text("Draw up \(volumeText)")
                                .font(Theme.Typography.body)
                                .foregroundStyle(Theme.muted)
                        }
                        Button("RECORD") {
                            recordMedication(entry)
                        }
                        .buttonStyle(.plain)
                        .font(Theme.Typography.recordButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityIdentifier("recordDoseButton")
                        .accessibilityLabel("Record \(entry.medication.name)")
                    }
                    .frame(minHeight: 56)
                }
            } header: {
                Text("Cardiac Arrest Medications")
                    .font(Theme.Typography.sectionTitle)
                    .foregroundStyle(Theme.accentText)
            }
            if let defib {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("First shock")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.goldLight)
                        Text(defib.firstShockText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(.white)
                        Button("RECORD") {
                            recordShock(joulesText: defib.firstShockText)
                        }
                        .buttonStyle(.plain)
                        .font(Theme.Typography.recordButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityIdentifier("recordFirstShockButton")
                        .accessibilityLabel("Record first shock")
                    }
                    .frame(minHeight: 56)
                    .listRowBackground(Theme.black)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Subsequent shocks")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.goldLight)
                        Text(defib.subsequentShockText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(.white)
                        Button("RECORD") {
                            recordShock(joulesText: defib.subsequentShockText)
                        }
                        .buttonStyle(.plain)
                        .font(Theme.Typography.recordButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityIdentifier("recordSubsequentShockButton")
                        .accessibilityLabel("Record subsequent shock")
                    }
                    .frame(minHeight: 56)
                    .listRowBackground(Theme.black)
                } header: {
                    Text("Defibrillation")
                        .font(Theme.Typography.sectionTitle)
                        .foregroundStyle(Theme.accentText)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .navigationTitle("Cardiac Arrest")
    }

    /// (medication, dose) pairs for this color's cardiac arrest doses,
    /// in guide order.
    private var arrestDoses: [(medication: Medication, dose: MedicationDose)] {
        guideStore.current.medications.compactMap { medication in
            medication.doses
                .first { $0.colorName == color.colorName && $0.isCardiacArrest }
                .map { (medication: medication, dose: $0) }
        }
    }

    /// The guide's defibrillation settings for this color, if it
    /// carries any. Absence hides the whole Defibrillation section.
    private var defib: DefibSettings? {
        guideStore.current.defib.first { $0.colorName == color.colorName }
    }

    /// Records an arrest medication's displayed dose against the
    /// current call, starting a new call first if none is active.
    /// One tap is one record — repeat doses record repeatedly, with
    /// no deduplication and no confirmation dialog. A failed write
    /// shows no confirmation; recording never interrupts the arrest
    /// flow with an error dialog.
    private func recordMedication(_ entry: (medication: Medication, dose: MedicationDose)) {
        if logStore.currentLog == nil {
            logStore.startNewCall()
        }
        let record = InterventionRecord(
            id: UUID(),
            timestamp: Date(),
            kind: .medication,
            colorName: color.colorName,
            medicationName: entry.medication.name,
            doseText: entry.dose.doseText,
            volumeText: entry.dose.volumeText,
            joulesText: nil
        )
        do {
            try logStore.append(record)
            lastRecordedAt = record.timestamp
        } catch {
            // No confirmation is shown; see the note above.
        }
    }

    /// Records a defibrillation shock against the current call,
    /// starting a new call first if none is active. The joules text
    /// is copied from the shock exactly as displayed; dose and volume
    /// do not apply to a shock and stay empty/nil. Same one-tap, no
    /// dialog, no deduplication semantics as medication recording.
    private func recordShock(joulesText: String) {
        if logStore.currentLog == nil {
            logStore.startNewCall()
        }
        let record = InterventionRecord(
            id: UUID(),
            timestamp: Date(),
            kind: .defibrillation,
            colorName: color.colorName,
            medicationName: nil,
            doseText: "",
            volumeText: nil,
            joulesText: joulesText
        )
        do {
            try logStore.append(record)
            lastRecordedAt = record.timestamp
        } catch {
            // No confirmation is shown; recording never interrupts
            // the arrest flow with an error dialog.
        }
    }
}
