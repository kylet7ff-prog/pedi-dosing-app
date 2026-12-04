//
//  LandingView.swift
//  PediDosing
//
//  The app's first page (Phase 9, Kyle 2026-12-03): the branding
//  header, then two buttons — PEDIATRIC and ADULT — with no
//  subtitle text under either (Kyle). PEDIATRIC goes to the
//  existing pediatric color home; ADULT goes to the adult
//  medications page. This view owns the app's NavigationStack;
//  the sections push onto it. The styling mirrors the unified
//  previews: PEDIATRIC is a light surface card with the
//  nine-segment PediTape strip on top, ADULT is the steel block.
//

import SwiftUI

struct LandingView: View {

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                BrandingHeaderView()
                VStack(spacing: 16) {
                    pediatricButton
                    adultButton
                    Spacer()
                }
                .padding(16)
            }
            .background(Theme.paper)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// PEDIATRIC: a surface card with the nine PediTape band
    /// colors as a strip across the top and the section name
    /// under it. No subtitle (Kyle, 2026-12-03).
    private var pediatricButton: some View {
        NavigationLink {
            HomeColorListView()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                tapeStrip
                Text("PEDIATRIC")
                    .font(Theme.Typography.arrestButton)
                    .foregroundStyle(Theme.ink)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Theme.line, lineWidth: 1.5)
            }
        }
        .accessibilityIdentifier("pediatricButton")
        .accessibilityLabel("Pediatric")
    }

    /// The nine band colors, smallest to largest, as the
    /// pediatric section's identifier strip.
    private var tapeStrip: some View {
        HStack(spacing: 3) {
            ForEach(tapeBands, id: \.self) { band in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Theme.bandColor(for: band))
                    .frame(height: 10)
            }
        }
        .accessibilityHidden(true)
    }

    private var tapeBands: [String] {
        ["Gray", "Pink", "Red", "Purple", "Yellow", "White", "Blue", "Orange", "Green"]
    }

    /// ADULT: the steel block. No subtitle (Kyle, 2026-12-03).
    private var adultButton: some View {
        NavigationLink {
            AdultMedicationListView()
        } label: {
            Text("ADULT")
                .font(Theme.Typography.arrestButton)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Theme.steel, in: RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityIdentifier("adultButton")
        .accessibilityLabel("Adult")
    }
}
