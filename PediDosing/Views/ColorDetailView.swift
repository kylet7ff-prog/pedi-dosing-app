//
//  ColorDetailView.swift
//  PediDosing
//
//  One PediTape color (Task 3.3). Layout, top to bottom: the color
//  band header (the band banner for the selected color), then the
//  red CARDIAC ARREST button directly below it, then the medication
//  list. The header and the button are pinned in the VStack before
//  the List so they can never scroll away. The button placement
//  refines Task 3.3's original "first element" rule per Kyle's
//  amendment (2026-12-03): the band header comes first, and the
//  button remains the first element of the medication-list area,
//  above every medication row. The button navigates to
//  CardiacArrestView (Task 3.5); medication rows navigate to
//  MedicationDetailView (Task 3.4). The button's styling is the
//  spec §6.1 component (Task 6.1): arrestRed fill, arrestRedDark
//  border, 72 pt minimum height. The medications are large
//  selectable buttons (spec §6.7, Kyle's amendment in Phase 6),
//  not plain rows.
//

import SwiftUI

struct ColorDetailView: View {

    let color: ColorBand

    @Environment(GuideStore.self) private var guideStore

    var body: some View {
        VStack(spacing: 0) {
            bandHeader

            NavigationLink {
                CardiacArrestView(color: color)
            } label: {
                Text("CARDIAC ARREST")
                    .font(Theme.Typography.arrestButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 72)
                    .background(Theme.arrestRed, in: RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Theme.arrestRedDark, lineWidth: 3)
                    }
            }
            .accessibilityIdentifier("cardiacArrestButton")
            .accessibilityLabel("Cardiac Arrest")
            .accessibilityHint("Shows arrest medications and defibrillation for this color")
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 4)

            List {
                ForEach(medicationsForColor, id: \.name) { medication in
                    NavigationLink {
                        MedicationDetailView(medication: medication, color: color)
                    } label: {
                        HStack {
                            Text(medication.name)
                                .font(Theme.Typography.medicationButton)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(Theme.Typography.secondary)
                                .foregroundStyle(Theme.muted)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.line, lineWidth: 2)
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
                }
            }
            .scrollContentBackground(.hidden)
        }
        .background(Theme.paper)
        .navigationTitle(color.colorName)
    }

    /// The color band header: a full-width banner in the band's own
    /// color carrying the band name and its weight range — the band
    /// identification for this screen, always as text beside the
    /// color (spec §3.2, §9.5). It is the first element on the
    /// screen, with the CARDIAC ARREST button directly below it
    /// (Kyle's amendment, 2026-12-03).
    private var bandHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(color.colorName)
                .font(Theme.Typography.screenTitle)
                .foregroundStyle(Theme.onBandColor(for: color.colorName))
            Text(weightRangeText)
                .font(Theme.Typography.secondary)
                .foregroundStyle(Theme.onBandColor(for: color.colorName))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.bandColor(for: color.colorName))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("colorBandHeader")
        .accessibilityLabel("\(color.colorName), \(Int(color.minWeightKg)) to \(Int(color.maxWeightKg)) kilograms")
    }

    private var weightRangeText: String {
        "\(Int(color.minWeightKg))–\(Int(color.maxWeightKg)) kg"
    }

    /// Every medication that has a dose for this color, in guide order.
    private var medicationsForColor: [Medication] {
        guideStore.current.medications.filter { medication in
            medication.doses.contains { $0.colorName == color.colorName }
        }
    }
}
