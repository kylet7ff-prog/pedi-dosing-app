//
//  ThemeTests.swift
//  PediDosingTests
//
//  Theme token cases (Task 6.1; palette reconciled in Phase 9):
//  the tokens in Theme.swift carry the UNIFIED preview palette —
//  the values both preview copies were unified on at Kyle's
//  direction (2026-12-03), recorded in docs/designer-specs.md §3.
//  These tests pin the values: each token must resolve to the
//  unified hex in the stated appearance, band colors must match
//  the unified BAND_COLORS table (with its paired foregrounds),
//  and the text pairs the design relies on must meet WCAG AA.
//  No clinical values appear in these tests.
//

import SwiftUI
import UIKit
import XCTest
@testable import PediDosing

final class ThemeTests: XCTestCase {

    // MARK: - Resolution helpers

    /// Resolves a theme color to RGB components (0...1) in the given
    /// appearance, the way the renderer would show it.
    private func components(
        _ color: Color,
        style: UIUserInterfaceStyle
    ) -> (red: CGFloat, green: CGFloat, blue: CGFloat) {
        let resolved = UIColor(color).resolvedColor(
            with: UITraitCollection(userInterfaceStyle: style)
        )
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (red, green, blue)
    }

    private func assertColor(
        _ color: Color,
        equalsHex hex: UInt32,
        style: UIUserInterfaceStyle = .light,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let c = components(color, style: style)
        let expected = (
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255
        )
        XCTAssertEqual(c.red, expected.red, accuracy: 0.01, "red channel", file: file, line: line)
        XCTAssertEqual(c.green, expected.green, accuracy: 0.01, "green channel", file: file, line: line)
        XCTAssertEqual(c.blue, expected.blue, accuracy: 0.01, "blue channel", file: file, line: line)
    }

    /// WCAG relative luminance of a resolved color.
    private func luminance(_ color: Color, style: UIUserInterfaceStyle) -> CGFloat {
        let c = components(color, style: style)
        func linearized(_ channel: CGFloat) -> CGFloat {
            channel <= 0.03928
                ? channel / 12.92
                : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearized(c.red)
            + 0.7152 * linearized(c.green)
            + 0.0722 * linearized(c.blue)
    }

    private func contrastRatio(
        _ foreground: Color,
        _ background: Color,
        style: UIUserInterfaceStyle = .light
    ) -> CGFloat {
        let first = luminance(foreground, style: style)
        let second = luminance(background, style: style)
        let (lighter, darker) = first >= second ? (first, second) : (second, first)
        return (lighter + 0.05) / (darker + 0.05)
    }

    // MARK: - Unified reds and fixed tokens

    func testUnifiedRedTokensMatchPreview() {
        // The one unified red, in both appearances.
        for token in [Theme.maroon, Theme.red, Theme.arrestRed] {
            assertColor(token, equalsHex: 0xB5121B, style: .light)
            assertColor(token, equalsHex: 0xD8232F, style: .dark)
        }
        assertColor(Theme.arrestRedDark, equalsHex: 0x8C0E15, style: .light)
        assertColor(Theme.arrestRedDark, equalsHex: 0xB5121B, style: .dark)

        assertColor(Theme.black, equalsHex: 0x101114, style: .light)
        assertColor(Theme.black, equalsHex: 0x0B0C0E, style: .dark)

        assertColor(Theme.gold, equalsHex: 0xB98A1C, style: .light)
        assertColor(Theme.gold, equalsHex: 0xC99B27, style: .dark)
        assertColor(Theme.goldLight, equalsHex: 0xE3B83C, style: .light)
        assertColor(Theme.goldLight, equalsHex: 0xE3B83C, style: .dark)
        assertColor(Theme.goldPale, equalsHex: 0xFDF3D7)
        assertColor(Theme.steel, equalsHex: 0x33383F, style: .light)
        assertColor(Theme.steel, equalsHex: 0x33383F, style: .dark)
    }

    // MARK: - Dynamic tokens

    func testDynamicTokensMatchUnifiedPalette() {
        assertColor(Theme.paper, equalsHex: 0xF4F2EE, style: .light)
        assertColor(Theme.paper, equalsHex: 0x131416, style: .dark)

        assertColor(Theme.card, equalsHex: 0xFFFFFF, style: .light)
        assertColor(Theme.card, equalsHex: 0x1D1F23, style: .dark)

        assertColor(Theme.surface2, equalsHex: 0xECEAE4, style: .light)
        assertColor(Theme.surface2, equalsHex: 0x26282D, style: .dark)

        assertColor(Theme.ink, equalsHex: 0x17181A, style: .light)
        assertColor(Theme.ink, equalsHex: 0xF2F0EA, style: .dark)

        assertColor(Theme.muted, equalsHex: 0x4C4F55, style: .light)
        assertColor(Theme.muted, equalsHex: 0xB6B9BF, style: .dark)

        assertColor(Theme.line, equalsHex: 0xD8D4C9, style: .light)
        assertColor(Theme.line, equalsHex: 0x3A3D44, style: .dark)

        assertColor(Theme.headerSubtle, equalsHex: 0xCFC7AE, style: .light)
        assertColor(Theme.headerSubtle, equalsHex: 0xCFC7AE, style: .dark)

        assertColor(Theme.accentText, equalsHex: 0xB5121B, style: .light)
        assertColor(Theme.accentText, equalsHex: 0xE3B83C, style: .dark)

        assertColor(Theme.notesBackground, equalsHex: 0xFFFFFF, style: .light)
        assertColor(Theme.notesBackground, equalsHex: 0x1D1F23, style: .dark)

        assertColor(Theme.volumeHeroBackground, equalsHex: 0xFDF0F0, style: .light)
        assertColor(Theme.volumeHeroBackground, equalsHex: 0x2A1517, style: .dark)
    }

    // MARK: - Band colors (unified BAND_COLORS)

    func testBandColorsMatchUnifiedTable() {
        assertColor(Theme.bandColor(for: "Gray"), equalsHex: 0x8A8D8F)
        assertColor(Theme.bandColor(for: "Pink"), equalsHex: 0xD6336C)
        assertColor(Theme.bandColor(for: "Red"), equalsHex: 0xC1272D)
        assertColor(Theme.bandColor(for: "Purple"), equalsHex: 0x6C3483)
        assertColor(Theme.bandColor(for: "Yellow"), equalsHex: 0xF2C200)
        assertColor(Theme.bandColor(for: "White"), equalsHex: 0xF4F4F2)
        assertColor(Theme.bandColor(for: "Blue"), equalsHex: 0x1F6FB2)
        assertColor(Theme.bandColor(for: "Orange"), equalsHex: 0xE67E22)
        assertColor(Theme.bandColor(for: "Green"), equalsHex: 0x2E8B57)
    }

    func testBandColorFallsBackToGrayForUnknownNames() {
        assertColor(Theme.bandColor(for: "Brown"), equalsHex: 0x8A8D8F)
    }

    func testBandColorMatchesFixtureNames() {
        // The synthetic fixture's invented bands resolve by substring
        // (Testred/Testblue/Testgreen are the only colors the app
        // shows until Phase 7).
        assertColor(Theme.bandColor(for: "Testred"), equalsHex: 0xC1272D)
        assertColor(Theme.bandColor(for: "Testblue"), equalsHex: 0x1F6FB2)
        assertColor(Theme.bandColor(for: "Testgreen"), equalsHex: 0x2E8B57)
    }

    func testWeightRowsUseTheWhiteBandTreatment() {
        // Kyle (2026-12-03): the 40 kg and 45 kg rows use a white
        // color square, like the White band.
        assertColor(Theme.bandColor(for: "40 kg"), equalsHex: 0xF4F4F2)
        assertColor(Theme.bandColor(for: "45 kg"), equalsHex: 0xF4F4F2)
        assertColor(Theme.onBandColor(for: "40 kg"), equalsHex: 0x17181A)
        assertColor(Theme.onBandColor(for: "45 kg"), equalsHex: 0x17181A)
    }

    func testOnBandForegroundsMatchUnifiedTable() {
        // White text on every band except Yellow and White, which
        // pair with dark text.
        for name in ["Gray", "Pink", "Red", "Purple", "Blue", "Orange", "Green"] {
            assertColor(Theme.onBandColor(for: name), equalsHex: 0xFFFFFF)
        }
        assertColor(Theme.onBandColor(for: "Yellow"), equalsHex: 0x1C1A05)
        assertColor(Theme.onBandColor(for: "White"), equalsHex: 0x17181A)
    }

    // MARK: - Contrast requirements (spec §3.3 / §9.6)

    func testDoseTextContrastMeetsAA() {
        // Dose and volume text is ink on paper/card: AA for normal
        // text (>= 4.5:1) in both appearances.
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.paper, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.card, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.paper, style: .dark), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.card, style: .dark), 4.5)
    }

    func testSecondaryTextContrastMeetsAA() {
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.muted, Theme.paper, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.muted, Theme.paper, style: .dark), 4.5)
    }

    func testButtonLabelContrastMeetsAA() {
        // RECORD label (white on the unified red) is normal text:
        // >= 4.5:1 in both appearances.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.maroon, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.maroon, style: .dark), 4.5)
        // CARDIAC ARREST label (white on arrestRed) is large text:
        // >= 3:1 per spec §9.6.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.arrestRed, style: .light), 3.0)
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.arrestRed, style: .dark), 3.0)
    }

    func testHeaderTextContrastMeetsAA() {
        // Both branding lines sit on the black header band.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.black, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.headerSubtle, Theme.black, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.goldLight, Theme.black, style: .light), 4.5)
    }

    func testVolumeHeroContrastMeetsAA() {
        // The draw-up number is ink on the hero fill, both
        // appearances; the "Draw up" label is the unified red.
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.volumeHeroBackground, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.ink, Theme.volumeHeroBackground, style: .dark), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.maroon, Theme.volumeHeroBackground, style: .light), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.maroon, Theme.volumeHeroBackground, style: .dark), 4.5)
    }
}
