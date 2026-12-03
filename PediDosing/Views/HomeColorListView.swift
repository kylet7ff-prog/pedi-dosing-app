//
//  HomeColorListView.swift
//  PediDosing
//
//  First screen: the PediTape color list (rows land in Task 3.2), with
//  the active guide's version and date in the footer so the crew can
//  always see which guide data the app is showing (design constraint).
//

import SwiftUI

struct HomeColorListView: View {

    @Environment(GuideStore.self) private var guideStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                }
                Text("Guide: \(guideStore.guideVersion) — \(guideStore.guideDate)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }
            .navigationTitle("PediTape Colors")
        }
    }
}
