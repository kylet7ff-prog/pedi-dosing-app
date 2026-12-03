//
//  CardiacArrestView.swift
//  PediDosing
//
//  Cardiac arrest for one color (Task 3.5): the color's arrest
//  medications with dose and draw-up volume, then — only when the
//  guide carries defibrillation settings for the color — a
//  Defibrillation section with the first and subsequent shock texts.
//  No defib entry for the color means the section is omitted
//  entirely: placeholder joules are never shown. Record buttons are
//  wired in Tasks 4.2 (medications) and 4.4 (shocks); until then
//  they render disabled.
//

import SwiftUI

struct CardiacArrestView: View {

    let color: ColorBand

    @Environment(GuideStore.self) private var guideStore

    var body: some View {
        List {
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
                            // Recording is wired in Task 4.2.
                        }
                        .disabled(true)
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
                            // Recording is wired in Task 4.4.
                        }
                        .disabled(true)
                    }
                    .frame(minHeight: 56)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Subsequent shocks")
                            .font(.headline)
                        Text(defib.subsequentShockText)
                            .font(.title2)
                            .fontWeight(.bold)
                        Button("RECORD") {
                            // Recording is wired in Task 4.4.
                        }
                        .disabled(true)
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
}
