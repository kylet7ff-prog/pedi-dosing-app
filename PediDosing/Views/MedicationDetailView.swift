//
//  MedicationDetailView.swift
//  PediDosing
//
//  One medication for one color (Task 3.4): the dose in the largest
//  type on the screen, the volume to draw up, the concentration, and
//  the guide notes verbatim — all display text from the guide data,
//  never computed by the app. The RECORD button is wired in Task 4.2;
//  until then it renders disabled.
//

import SwiftUI

struct MedicationDetailView: View {

    let medication: Medication
    let color: ColorBand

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
            Button("RECORD") {
                // Recording is wired in Task 4.2.
            }
            .font(.title3)
            .fontWeight(.bold)
            .frame(maxWidth: .infinity, minHeight: 56)
            .disabled(true)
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
}
