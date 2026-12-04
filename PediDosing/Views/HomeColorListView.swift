//
//  HomeColorListView.swift
//  PediDosing
//
//  First screen: the PediTape color list, smallest to largest, with
//  the active guide's version and date in the footer so the crew can
//  always see which guide data the app is showing (design constraint).
//  The toolbar links reach the call logs (Task 4.3): Current Call,
//  badged with the active call's record count, and Past Calls.
//

import SwiftUI

struct HomeColorListView: View {

    @Environment(GuideStore.self) private var guideStore
    @Environment(LogStore.self) private var logStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    ForEach(sortedColors, id: \.colorName) { color in
                        NavigationLink {
                            ColorDetailView(color: color)
                        } label: {
                            HStack {
                                Text(color.colorName)
                                    .font(.headline)
                                Spacer()
                                Text(weightRangeText(for: color))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(minHeight: 56)
                        }
                        .listRowBackground(bandColor(for: color.colorName).opacity(0.25))
                    }
                }
                Text("Guide: \(guideStore.guideVersion) — \(guideStore.guideDate)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }
            .navigationTitle("PediTape Colors")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        CallLogView()
                    } label: {
                        HStack(spacing: 6) {
                            Text("Current Call")
                            if recordCount > 0 {
                                Text("\(recordCount)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.red, in: Capsule())
                            }
                        }
                    }
                    .accessibilityIdentifier("currentCallButton")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        PastLogsView()
                    } label: {
                        Text("Past Calls")
                    }
                    .accessibilityIdentifier("pastCallsButton")
                }
            }
        }
    }

    private var recordCount: Int {
        logStore.currentLog?.records.count ?? 0
    }

    private var sortedColors: [ColorBand] {
        guideStore.current.colors.sorted {
            $0.representativeWeightKg < $1.representativeWeightKg
        }
    }

    private func weightRangeText(for color: ColorBand) -> String {
        "\(Int(color.minWeightKg))–\(Int(color.maxWeightKg)) kg"
    }

    /// System-color tint by band name. The exact theme waits for the
    /// SPA Designer specs in Phase 6; until then this maps a band name
    /// to the nearest system color (white/grey bands read as light gray
    /// so the row tint stays visible).
    private func bandColor(for colorName: String) -> Color {
        let name = colorName.lowercased()
        if name.contains("red") { return .red }
        if name.contains("blue") { return .blue }
        if name.contains("green") { return .green }
        if name.contains("yellow") { return .yellow }
        if name.contains("orange") { return .orange }
        if name.contains("purple") { return .purple }
        if name.contains("pink") { return .pink }
        return .gray
    }
}
