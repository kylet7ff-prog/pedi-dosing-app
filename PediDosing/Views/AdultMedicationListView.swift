//
//  AdultMedicationListView.swift
//  PediDosing
//
//  The adult medications page (Phase 9, Kyle 2026-12-03): it
//  mirrors a pediatric color page — a steel "ADULT" header block,
//  the red CARDIAC ARREST button directly below it, then the
//  medication list. Each medication is listed once, sorted A–Z
//  (21 medications from the verified adult guide data, with
//  Kyle's deletions applied in the dataset). Medication rows are
//  the same large selectable buttons as the color page's; a tap
//  opens the medication's page with its per-protocol sections.
//

import SwiftUI

struct AdultMedicationListView: View {

    @Environment(AdultGuideStore.self) private var adultGuideStore

    var body: some View {
        VStack(spacing: 0) {
            adultHeader

            NavigationLink {
                AdultCardiacArrestView()
            } label: {
                // The shared button face (Theme.swift), identical
                // to the color page's arrest button (Phase 9).
                CardiacArrestButtonLabel()
            }
            .accessibilityIdentifier("adultCardiacArrestButton")
            .accessibilityLabel("Cardiac Arrest")
            .accessibilityHint("Shows arrest medications and defibrillation for adults")
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 4)

            List {
                ForEach(adultGuideStore.groups) { group in
                    NavigationLink {
                        AdultMedicationDetailView(group: group)
                    } label: {
                        HStack {
                            Text(group.displayName)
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
        .navigationTitle("Adult")
    }

    /// The steel ADULT header block — the adult page's equivalent
    /// of the color page's band header.
    private var adultHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("ADULT")
                .font(Theme.Typography.screenTitle)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.steel)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("adultBandHeader")
        .accessibilityLabel("Adult")
    }
}
