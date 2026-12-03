//
//  MedicationDetailView.swift
//  PediDosing
//
//  One medication for one color (Task 3.4): the dose in the largest
//  type on the screen, the volume to draw up, the concentration, and
//  the guide notes verbatim — all display text from the guide data,
//  never computed by the app. The RECORD button (Task 4.2) appends
//  the displayed dose with the exact tap time to the current call
//  log, starting a new call first if none is active; one tap is one
//  record, with no confirmation dialog — gloves, under pressure.
//

import SwiftUI

struct MedicationDetailView: View {

    let medication: Medication
    let color: ColorBand

    @Environment(LogStore.self) private var logStore
    @State private var lastRecordedAt: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let dose {
                Text(dose.doseText)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                if let volumeText = dose.volumeText {
                    Text("Draw up \(volumeText)")
                        .font(.title2)
                }
            }
            Text(medication.concentration)
                .foregroundStyle(.secondary)
            if let notes = medication.notes {
                Text(notes)
            }
            Spacer()
            if let lastRecordedAt {
                Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                    .font(.headline)
                    .accessibilityIdentifier("recordConfirmation")
            }
            Button("RECORD") {
                recordDose()
            }
            .font(.title3)
            .fontWeight(.bold)
            .frame(maxWidth: .infinity, minHeight: 56)
            .accessibilityIdentifier("recordDoseButton")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .navigationTitle(medication.name)
    }

    /// This medication's dose for the selected color — the dose this
    /// screen is reached with; the color list only links medications
    /// that have one.
    private var dose: MedicationDose? {
        medication.doses.first { $0.colorName == color.colorName }
    }

    /// Records the displayed dose against the current call. A failed
    /// write shows no confirmation; recording never interrupts the
    /// dosing flow with an error dialog mid-call.
    private func recordDose() {
        guard let dose else { return }
        if logStore.currentLog == nil {
            logStore.startNewCall()
        }
        let record = InterventionRecord(
            id: UUID(),
            timestamp: Date(),
            kind: .medication,
            colorName: color.colorName,
            medicationName: medication.name,
            doseText: dose.doseText,
            volumeText: dose.volumeText,
            joulesText: nil
        )
        do {
            try logStore.append(record)
            lastRecordedAt = record.timestamp
        } catch {
            // No confirmation is shown; see the note above.
        }
    }
}
