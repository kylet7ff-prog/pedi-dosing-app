//
//  HomeColorListView.swift
//  PediDosing
//
//  First screen: the branding header (spec §5), the PediTape color
//  list, smallest to largest, and the active guide's version and
//  date in the footer so the crew can always see which guide data
//  the app is showing (design constraint). The toolbar links reach
//  the call logs (Task 4.3): Current Call, badged with the active
//  call's record count, and Past Calls. Colors and type come from
//  Theme (Task 6.1, spec §3–§4).
//

import SwiftUI

struct HomeColorListView: View {

    @Environment(GuideStore.self) private var guideStore
    @Environment(LogStore.self) private var logStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                BrandingHeaderView()
                List {
                    ForEach(sortedColors, id: \.colorName) { color in
                        NavigationLink {
                            ColorDetailView(color: color)
                        } label: {
                            HStack {
                                Text(color.colorName)
                                    .font(Theme.Typography.rowTitle)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                Text(weightRangeText(for: color))
                                    .font(Theme.Typography.secondary)
                                    .foregroundStyle(Theme.muted)
                            }
                            .frame(minHeight: 56)
                        }
                        .listRowBackground(Theme.bandColor(for: color.colorName).opacity(0.25))
                        .accessibilityLabel("\(color.colorName), \(Int(color.minWeightKg)) to \(Int(color.maxWeightKg)) kilograms")
                    }
                }
                .scrollContentBackground(.hidden)
                Text("Guide: \(guideStore.guideVersion) — \(guideStore.guideDate)")
                    .font(Theme.Typography.footer)
                    .foregroundStyle(Theme.muted)
                    .padding(.vertical, 8)
            }
            .background(Theme.paper)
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
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Theme.gold, in: Capsule())
                            }
                        }
                    }
                    .accessibilityIdentifier("currentCallButton")
                    .accessibilityLabel("Current call")
                    .accessibilityValue(recordCount > 0 ? "\(recordCount) records" : "")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        PastLogsView()
                    } label: {
                        Text("Past Calls")
                    }
                    .accessibilityIdentifier("pastCallsButton")
                    .accessibilityLabel("Past calls")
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
}
