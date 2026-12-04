//
//  MedicationDetailView.swift
//  PediDosing
//
//  One medication for one color (Task 3.4): the screen opens with
//  a header block — the medication name over the band line — on a
//  background of the band's own color (Kyle's amendment,
//  2026-12-03; Theme.bandColor / Theme.onBandColor, spec §3.2,
//  the same treatment as the color screen's band header). Below
//  it, the draw-up volume is the highlighted hero — the mL is
//  what the paramedic acts on (Kyle's Phase 6 amendment, spec
//  §7.3) — with the dose directly under it, then the
//  concentration, then the guide notes verbatim and in full in
//  their own panel. All display text comes from the guide data,
//  never computed by the app. The RECORD button (Task 4.2)
//  appends the displayed dose with the exact tap time to the
//  current call log, starting a new call first if none is
//  active; one tap is one record, with no confirmation dialog —
//  gloves, under pressure. Colors and type come from Theme
//  (Task 6.1, spec §3–§4, §6.2, §7.3).
//

import SwiftUI

struct MedicationDetailView: View {

    let medication: Medication
    let color: ColorBand

    @Environment(LogStore.self) private var logStore
    @State private var lastRecordedAt: Date?

    /// The displayed name — the guide name plus Kyle's ratio
    /// label for the Epinephrine entries (Phase 9). Used in the
    /// header, the navigation title, and the recorded log entry,
    /// matching the previews.
    private var displayName: String {
        MedicationDisplayName.displayName(forMedicationName: medication.name)
    }

    var body: some View {
        // The band-color header is pinned above the scrolling
        // column, so the medication and its band stay identified at
        // every scroll position — the same placement as the color
        // screen's band header above its list.
        VStack(spacing: 0) {
            medicationHeader

            // A scrolling column (spec §7.3, §9.2): at the largest
            // text sizes the content scrolls instead of clipping,
            // so the dose, the full notes, and the RECORD button
            // are always reachable. The column is capped at 800 pt
            // and centered on iPad (spec §8).
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let dose {
                        if let volumeText = dose.volumeText {
                            // The draw-up volume is the hero (spec §7.3):
                            // the unified preview's .volhero panel —
                            // pale red fill, red border, red label,
                            // ink number, in both appearances.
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
                            Text(dose.doseText)
                                .font(Theme.Typography.dose)
                                .foregroundStyle(Theme.ink)
                        } else {
                            // No volume in the guide for this dose: the
                            // dose itself takes the hero treatment
                            // (spec §7.3).
                            Text(dose.doseText)
                                .font(Theme.Typography.volumeHero)
                                .foregroundStyle(Theme.ink)
                        }
                    }
                    Text(medication.concentration)
                        .font(Theme.Typography.body)
                        .foregroundStyle(Theme.muted)
                    if let notes = medication.notes {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Guide notes")
                                .font(Theme.Typography.sectionTitle)
                                .textCase(.uppercase)
                                .foregroundStyle(Theme.accentText)
                            Text(notes)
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
                    if let lastRecordedAt {
                        Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.ink)
                            .accessibilityIdentifier("recordConfirmation")
                    }
                    Button("RECORD") {
                        recordDose()
                    }
                    .buttonStyle(.plain)
                    .font(Theme.Typography.recordButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityIdentifier("recordDoseButton")
                    .accessibilityLabel("Record \(displayName)")
                }
                .padding()
                .frame(maxWidth: 800, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Theme.paper)
        .navigationTitle(displayName)
    }

    /// The medication header: the medication name over the band
    /// line (band name + weight range), on a full-width background
    /// of the band's own color with its paired text color — the
    /// same treatment as the color screen's band header (spec
    /// §3.2, §9.5: band identity is never carried by color alone,
    /// so the band is always named as text).
    private var medicationHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(displayName)
                .font(Theme.Typography.screenTitle)
                .foregroundStyle(Theme.onBandColor(for: color.colorName))
            Text(bandLineText)
                .font(Theme.Typography.secondary)
                .foregroundStyle(Theme.onBandColor(for: color.colorName))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.bandColor(for: color.colorName))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("medicationDetailHeader")
        .accessibilityLabel("\(displayName), \(color.colorName), \(Int(color.minWeightKg)) to \(Int(color.maxWeightKg)) kilograms")
    }

    private var bandLineText: String {
        "\(color.colorName) · \(Int(color.minWeightKg))–\(Int(color.maxWeightKg)) kg"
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
            medicationName: displayName,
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
