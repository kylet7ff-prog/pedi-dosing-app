//
//  ColorDetailView.swift
//  PediDosing
//
//  One PediTape color (Task 3.3). HARD REQUIREMENT: the red CARDIAC
//  ARREST button is the first element at the top of this screen, above
//  the medication list — it is pinned in the VStack before the List so
//  it can never scroll away or render below a medication row. The
//  button becomes a NavigationLink to CardiacArrestView in Task 3.5;
//  medication rows navigate to MedicationDetailView (Task 3.4).
//

import SwiftUI

struct ColorDetailView: View {

    let color: ColorBand

    @Environment(GuideStore.self) private var guideStore

    var body: some View {
        VStack(spacing: 0) {
            Button {
                // Destination (CardiacArrestView) is wired in Task 3.5.
            } label: {
                Text("CARDIAC ARREST")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
            }
            .background(Color.red)
            .accessibilityIdentifier("cardiacArrestButton")

            List {
                ForEach(medicationsForColor, id: \.name) { medication in
                    NavigationLink {
                        MedicationDetailView(medication: medication, color: color)
                    } label: {
                        Text(medication.name)
                            .font(.headline)
                            .frame(minHeight: 56)
                    }
                }
            }
        }
        .navigationTitle(color.colorName)
    }

    /// Every medication that has a dose for this color, in guide order.
    private var medicationsForColor: [Medication] {
        guideStore.current.medications.filter { medication in
            medication.doses.contains { $0.colorName == color.colorName }
        }
    }
}
