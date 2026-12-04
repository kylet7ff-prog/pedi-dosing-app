//
//  Theme.swift
//  PediDosing
//
//  Color and typography tokens (Task 6.1; palette reconciled in
//  Phase 9, Kyle 2026-12-04): the values are the UNIFIED palette
//  of the two preview copies — on Kyle's direction (2026-12-03)
//  both previews were unified on the in-app preview's colors, and
//  the app now follows that single source of truth, superseding
//  the Phase 6 palette transcribed from the file preview's old
//  stylesheet (maroon #6D0D0D family). Token names are unchanged
//  so views did not need rewiring; several tokens now resolve to
//  the unified values (maroon/red/arrestRed are the one unified
//  red, differing only by appearance). docs/designer-specs.md §3
//  records the new table. ThemeTests pins the values.
//

import SwiftUI
import UIKit

enum Theme {

    // MARK: - Unified reds (preview --red / --red-dark)

    /// Branding header and defibrillation panel background.
    /// Preview `--black`.
    static let black = Color.dynamic(light: 0x101114, dark: 0x0B0C0E)

    /// Primary action fill (RECORD buttons); AccentColor matches
    /// it. The unified preview `--red` — this token carried the
    /// Phase 6 maroon (#6D0D0D) until Phase 9 superseded it.
    static let maroon = Color.dynamic(light: 0xB5121B, dark: 0xD8232F)

    /// The same unified red: chevron stripe, pressed states.
    /// Preview `--red`.
    static let red = Color.dynamic(light: 0xB5121B, dark: 0xD8232F)

    /// CARDIAC ARREST button fill; record-count badge fill.
    /// Preview `--red` (the arrest button is the same red, with a
    /// `--red-dark` bottom edge).
    static let arrestRed = Color.dynamic(light: 0xB5121B, dark: 0xD8232F)

    /// CARDIAC ARREST button border and bottom edge.
    /// Preview `--red-dark`.
    static let arrestRedDark = Color.dynamic(light: 0x8C0E15, dark: 0xB5121B)

    /// Chevron stripe; border accent (guide-notes panels).
    /// Preview `--gold`.
    static let gold = Color.dynamic(light: 0xB98A1C, dark: 0xC99B27)

    /// Accent text on `black` (defib headings and row labels).
    /// Preview `--gold-bright`.
    static let goldLight = Color(hex: 0xE3B83C)

    /// Highlight fill behind status text; never a text color.
    /// (Retained from Phase 6; the draw-up hero no longer uses
    /// it — see `volumeHeroBackground`.)
    static let goldPale = Color(hex: 0xFDF3D7)

    /// The ADULT header block and ADULT landing button — the
    /// preview's steel. Same in both appearances.
    static let steel = Color(hex: 0x33383F)

    // MARK: - Dynamic colors (preview :root / dark :root)

    /// Screen background. Preview `--bg`.
    static let paper = Color.dynamic(light: 0xF4F2EE, dark: 0x131416)

    /// Row and card background. Preview `--surface`.
    static let card = Color.dynamic(light: 0xFFFFFF, dark: 0x1D1F23)

    /// Lower-emphasis surface. Preview `--surface2`.
    static let surface2 = Color.dynamic(light: 0xECEAE4, dark: 0x26282D)

    /// Primary text, including all dose and volume text.
    /// Preview `--ink`.
    static let ink = Color.dynamic(light: 0x17181A, dark: 0xF2F0EA)

    /// Secondary text (weight ranges, concentration, footer).
    /// Preview `--ink2`.
    static let muted = Color.dynamic(light: 0x4C4F55, dark: 0xB6B9BF)

    /// Row borders and dividers. Preview `--line`.
    static let line = Color.dynamic(light: 0xD8D4C9, dark: 0x3A3D44)

    /// The "Medication Dosing Guide" line and supporting text on
    /// the black branding header.
    static let headerSubtle = Color(hex: 0xCFC7AE)

    /// Section titles and emphasized labels on the screen
    /// background: the unified red on light, gold-bright on dark
    /// (the preview's heading colors).
    static let accentText = Color.dynamic(light: 0xB5121B, dark: 0xE3B83C)

    /// Guide-notes panel fill on medication detail: the preview's
    /// surface color, with a gold border. Equals `card`.
    static let notesBackground = Color.dynamic(light: 0xFFFFFF, dark: 0x1D1F23)

    /// Draw-up volume hero fill on medication detail — the
    /// preview's .volhero: pale red with a red border on light,
    /// deep red-black on dark.
    static let volumeHeroBackground = Color.dynamic(light: 0xFDF0F0, dark: 0x2A1517)

    // MARK: - PediTape band colors (unified preview BAND_COLORS)

    /// The band's color, matched by name substring (the synthetic
    /// fixture's Testred/Testblue/Testgreen resolve to Red/Blue/
    /// Green). The 40 kg / 45 kg rows use the White treatment, as
    /// in the previews. Unknown names fall back to Gray.
    static func bandColor(for colorName: String) -> Color {
        switch band(for: colorName) {
        case .gray: return Color(hex: 0x8A8D8F)
        case .pink: return Color(hex: 0xD6336C)
        case .red: return Color(hex: 0xC1272D)
        case .purple: return Color(hex: 0x6C3483)
        case .yellow: return Color(hex: 0xF2C200)
        case .white: return Color(hex: 0xF4F4F2)
        case .blue: return Color(hex: 0x1F6FB2)
        case .orange: return Color(hex: 0xE67E22)
        case .green: return Color(hex: 0x2E8B57)
        }
    }

    /// The text color paired with a solid band color in the
    /// unified table: white on every band except Yellow
    /// (#1C1A05) and White / 40 kg / 45 kg (#17181A). Band
    /// identity is never carried by color alone; the band's name
    /// is always shown as text.
    static func onBandColor(for colorName: String) -> Color {
        switch band(for: colorName) {
        case .yellow: return Color(hex: 0x1C1A05)
        case .white: return Color(hex: 0x17181A)
        default: return .white
        }
    }

    private enum Band {
        case gray, pink, red, purple, yellow, white, blue, orange, green
    }

    private static func band(for colorName: String) -> Band {
        let name = colorName.lowercased()
        if name.contains("kg") { return .white }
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

/// The red CARDIAC ARREST button face, shared by the color
/// detail screen and the adult medications page (Phase 9) so the
/// button is identical in both sections — the previews were
/// unified the same way at Kyle's direction.
struct CardiacArrestButtonLabel: View {

    var body: some View {
        Text("CARDIAC ARREST")
            .font(Theme.Typography.arrestButton)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(Theme.arrestRed, in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Theme.arrestRedDark, lineWidth: 3)
            }
    }
}

/// The branding header (spec §5): a black band —
/// "CONTRA COSTA FIRE" over "Medication Dosing Guide" (Kyle's
/// copy, 2026-12-03 — the subline covers both the pediatric and
/// adult sections) — with the red-and-gold ConFire chevron stripe
/// directly under it. Shown on the landing screen; screens inside
/// the stack keep their navigation titles.
struct BrandingHeaderView: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("CONTRA COSTA FIRE")
                    .font(Theme.Typography.screenTitle)
                    .tracking(0.4)
                    .foregroundStyle(.white)
                Text("Medication Dosing Guide")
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
        .accessibilityLabel("Contra Costa Fire. Medication Dosing Guide.")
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
