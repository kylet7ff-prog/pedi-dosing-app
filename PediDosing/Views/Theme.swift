//
//  Theme.swift
//  PediDosing
//
//  Color and typography tokens (Task 6.1): a verbatim transcription
//  of the SPA Designer specs (docs/designer-specs.md), which took
//  every value from the ConFire preview stylesheet — the engine
//  livery Kyle chose for the theme. Each token cites its spec
//  section. Views consume these tokens only; no view names a raw
//  color or a fixed font size. ThemeTests pins the transcription.
//

import SwiftUI
import UIKit

enum Theme {

    // MARK: - Fixed colors (spec §3.1 — same in both appearances)

    /// Branding header and defibrillation panel background.
    /// Spec §3.1 — preview `--black`.
    static let black = Color(hex: 0x111111)

    /// Primary action fill (RECORD buttons); AccentColor matches it.
    /// Spec §3.1 — preview `--maroon`.
    static let maroon = Color(hex: 0x6D0D0D)

    /// Engine body red: RECORD pressed state, chevron stripe.
    /// Spec §3.1 — preview `--red`.
    static let red = Color(hex: 0xB71C1C)

    /// CARDIAC ARREST button fill; record-count badge fill.
    /// Spec §3.1 — preview `--arrest`.
    static let arrestRed = Color(hex: 0xC00000)

    /// CARDIAC ARREST button border and bottom edge.
    /// Spec §3.1 — preview arrest button border/shadow.
    static let arrestRedDark = Color(hex: 0x7A0000)

    /// Chevron stripe; border accent on dark fills.
    /// Spec §3.1 — preview `--gold`.
    static let gold = Color(hex: 0xC9A227)

    /// Accent text on `black` (defib headings and row labels).
    /// Spec §3.1 — preview `--gold-lt`.
    static let goldLight = Color(hex: 0xE6C65A)

    /// Highlight fill behind status text; never a text color.
    /// Spec §3.1 — preview status highlight.
    static let goldPale = Color(hex: 0xFDF3D7)

    // MARK: - Dynamic colors (spec §3.1 — light / dark values)

    /// Screen background. Spec §3.1 — preview `--paper`; dark value
    /// is the preview's own dark surface `#1a1a1a`.
    static let paper = Color.dynamic(light: 0xFAF7F2, dark: 0x1A1A1A)

    /// Row and card background. Spec §3.1 — preview `--card`; dark
    /// value is the preview's defib row surface `#262626`.
    static let card = Color.dynamic(light: 0xFFFFFF, dark: 0x262626)

    /// Primary text, including all dose and volume text.
    /// Spec §3.1 — preview `--ink`; dark value is the preview's
    /// text-on-dark white.
    static let ink = Color.dynamic(light: 0x1A1A1A, dark: 0xFFFFFF)

    /// Secondary text (weight ranges, concentration, footer).
    /// Spec §3.1 — preview `--muted`; dark value is the preview's
    /// header subtitle `#cfc7ae`.
    static let muted = Color.dynamic(light: 0x5C5648, dark: 0xCFC7AE)

    /// Row borders and dividers. Spec §3.1 — preview `--line`; dark
    /// value is the preview's defib row border `#444`.
    static let line = Color.dynamic(light: 0xDDD5C7, dark: 0x444444)

    /// The "Pediatric Dosing Guide" line and supporting text on the
    /// black branding header. Spec §3.1 — preview header `.t2` color.
    static let headerSubtle = Color(hex: 0xCFC7AE)

    /// Section titles and emphasized labels on the screen
    /// background. Spec §3.1 — light `--maroon`; dark `--gold-lt`,
    /// the preview's heading color on dark surfaces.
    static let accentText = Color.dynamic(light: 0x6D0D0D, dark: 0xE6C65A)

    /// Guide-notes panel fill on Medication detail. Spec §3.1 —
    /// preview notes panel; dark value equals dark `card`.
    static let notesBackground = Color.dynamic(light: 0xFFFDF4, dark: 0x262626)

    // MARK: - PediTape band colors (spec §3.2)

    /// The band's color, matched by name substring (the synthetic
    /// fixture's Testred/Testblue/Testgreen resolve to Red/Blue/
    /// Green). Unknown names fall back to Gray. Spec §3.2.
    static func bandColor(for colorName: String) -> Color {
        switch band(for: colorName) {
        case .gray: return Color(hex: 0x9E9E9E)
        case .pink: return Color(hex: 0xF48FB1)
        case .red: return Color(hex: 0xE53935)
        case .purple: return Color(hex: 0x8E24AA)
        case .yellow: return Color(hex: 0xFDD835)
        case .white: return Color(hex: 0xEEEEEE)
        case .blue: return Color(hex: 0x1E88E5)
        case .orange: return Color(hex: 0xFB8C00)
        case .green: return Color(hex: 0x43A047)
        }
    }

    /// The text color to pair with a solid band color — white only
    /// on Purple, black on every other band (spec §3.2's computed
    /// higher-contrast pairing). Band identity is never carried by
    /// color alone; the band's name is always shown as text (§9.5).
    static func onBandColor(for colorName: String) -> Color {
        band(for: colorName) == .purple ? .white : .black
    }

    private enum Band {
        case gray, pink, red, purple, yellow, white, blue, orange, green
    }

    private static func band(for colorName: String) -> Band {
        let name = colorName.lowercased()
        if name.contains("purple") { return .purple }
        if name.contains("pink") { return .pink }
        if name.contains("yellow") { return .yellow }
        if name.contains("white") { return .white }
        if name.contains("blue") { return .blue }
        if name.contains("orange") { return .orange }
        if name.contains("green") { return .green }
        if name.contains("red") { return .red }
        return .gray
    }

    // MARK: - Typography (spec §4 — Dynamic Type styles only)

    enum Typography {
        /// Draw-up volume on Medication detail — the highlighted,
        /// most prominent text on the screen (spec §4, §7.3;
        /// Kyle's amendment: the mL is what the paramedic acts on).
        static let volumeHero: Font = .largeTitle.weight(.black)
        /// Dose text on Medication detail — second in the hierarchy,
        /// directly under the draw-up volume. Spec §4, §7.3.
        static let dose: Font = .title.weight(.bold)
        /// Dose and joule values on Cardiac arrest rows; "Draw up …"
        /// lines outside Medication detail. Spec §4.
        static let volume: Font = .title2.weight(.semibold)
        /// Branding header line 1. Spec §4.
        static let screenTitle: Font = .title3.weight(.bold)
        /// Color names, medication names, log record names. Spec §4.
        static let rowTitle: Font = .headline
        /// Guide notes and supporting body text. Spec §4.
        static let body: Font = .body
        /// Weight ranges and supporting lines. Spec §4.
        static let secondary: Font = .subheadline
        /// Guide version/date footer. Spec §4.
        static let footer: Font = .footnote
        /// CARDIAC ARREST button label. Spec §4.
        static let arrestButton: Font = .title2.weight(.black)
        /// RECORD button labels. Spec §4.
        static let recordButton: Font = .title3.weight(.bold)
        /// Medication names on Color detail's selectable medication
        /// buttons. Spec §4, §6.7.
        static let medicationButton: Font = .title3.weight(.bold)
        /// Section headers. Spec §4.
        static let sectionTitle: Font = .headline.weight(.bold)
    }
}

// MARK: - Branding components (spec §5)

/// The Home screen's branding header (spec §5): a black band —
/// "CONTRA COSTA FIRE" over "Pediatric Dosing Guide", Kyle's exact
/// copy — with the red-and-gold ConFire chevron stripe directly
/// under it. Shown on Home only; screens inside the stack keep
/// their navigation titles.
struct BrandingHeaderView: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("CONTRA COSTA FIRE")
                    .font(Theme.Typography.screenTitle)
                    .tracking(0.4)
                    .foregroundStyle(.white)
                Text("Pediatric Dosing Guide")
                    .font(Theme.Typography.secondary)
                    .foregroundStyle(Theme.headerSubtle)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.black)

            ChevronStripeView()
        }
        // One VoiceOver element for the whole band (spec §9.3).
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Contra Costa Fire. Pediatric Dosing Guide.")
    }
}

/// The red-and-gold diagonal chevron band from the rigs (spec §5):
/// alternating hard-stop diagonal stripes, 10 pt tall.
struct ChevronStripeView: View {

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Theme.red, location: 0),
                .init(color: Theme.red, location: 0.25),
                .init(color: Theme.gold, location: 0.25),
                .init(color: Theme.gold, location: 0.5),
                .init(color: Theme.red, location: 0.5),
                .init(color: Theme.red, location: 0.75),
                .init(color: Theme.gold, location: 0.75),
                .init(color: Theme.gold, location: 1),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(height: 10)
    }
}

// MARK: - Hex construction

private extension Color {

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    /// A color that resolves to the light hex in light appearance
    /// and the dark hex in dark appearance (spec §3.1's dynamic
    /// tokens).
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
