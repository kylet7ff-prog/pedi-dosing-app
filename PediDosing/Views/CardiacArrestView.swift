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
//  where the Defibrillation section itself is shown.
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
                        .font(.headline)
                        .accessibilityIdentifier("recordConfirmation")
                }
            }
            Section("Cardiac Arrest Medications") {
                ForEach(arrestDoses, id: \.medication.name) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.medication.name)
                            .font(.headline)
                        Text(entry.dose.doseText)
                            .font(.title2)
                            .fontWeight(.bold)
                        if let volumeText = entry.dose.volumeText {
                            Text("Draw up \(volumeText)")
                        }
                        Button("RECORD") {
                            recordMedication(entry)
                        }
                        .accessibilityIdentifier("recordDoseButton")
                    }
                    .frame(minHeight: 56)
                }
            }
            if let defib {
                Section("Defibrillation") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("First shock")
                            .font(.headline)
                        Text(defib.firstShockText)
                            .font(.title2)
                            .fontWeight(.bold)
                        Button("RECORD") {
                            recordShock(joulesText: defib.firstShockText)
                        }
                        .accessibilityIdentifier("recordFirstShockButton")
                    }
                    .frame(minHeight: 56)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Subsequent shocks")
                            .font(.headline)
                        Text(defib.subsequentShockText)
                            .font(.title2)
                            .fontWeight(.bold)
                        Button("RECORD") {
                            recordShock(joulesText: defib.subsequentShockText)
                        }
                        .accessibilityIdentifier("recordSubsequentShockButton")
                    }
                    .frame(minHeight: 56)
                }
            }
        }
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
