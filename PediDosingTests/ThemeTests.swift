//
//  ThemeTests.swift
//  PediDosingTests
//
//  Theme token cases (Task 6.1): the tokens in Theme.swift are a
//  verbatim transcription of the SPA Designer specs
//  (docs/designer-specs.md §3), which took every hex from the ConFire
//  preview stylesheet — so these tests pin the transcription: each
//  token must resolve to the spec's hex in the stated appearance,
//  band colors must match the spec's PediTape table, and the text
//  pairs the design relies on must meet the WCAG AA ratios the spec
//  requires (§3.3 / §9.6). No clinical values appear in these tests.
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

    // MARK: - Fixed tokens (spec §3.1)

    func testFixedTokensMatchSpecHex() {
        assertColor(Theme.black, equalsHex: 0x111111)
        assertColor(Theme.maroon, equalsHex: 0x6D0D0D)
        assertColor(Theme.red, equalsHex: 0xB71C1C)
        assertColor(Theme.arrestRed, equalsHex: 0xC00000)
        assertColor(Theme.arrestRedDark, equalsHex: 0x7A0000)
        assertColor(Theme.gold, equalsHex: 0xC9A227)
        assertColor(Theme.goldLight, equalsHex: 0xE6C65A)
        assertColor(Theme.goldPale, equalsHex: 0xFDF3D7)
        // Fixed tokens do not change with the appearance.
        assertColor(Theme.arrestRed, equalsHex: 0xC00000, style: .dark)
        assertColor(Theme.maroon, equalsHex: 0x6D0D0D, style: .dark)
    }

    // MARK: - Dynamic tokens (spec §3.1)

    func testDynamicTokensMatchSpecInLightAndDark() {
        assertColor(Theme.paper, equalsHex: 0xFAF7F2, style: .light)
        assertColor(Theme.paper, equalsHex: 0x1A1A1A, style: .dark)

        assertColor(Theme.card, equalsHex: 0xFFFFFF, style: .light)
        assertColor(Theme.card, equalsHex: 0x262626, style: .dark)

        assertColor(Theme.ink, equalsHex: 0x1A1A1A, style: .light)
        assertColor(Theme.ink, equalsHex: 0xFFFFFF, style: .dark)

        assertColor(Theme.muted, equalsHex: 0x5C5648, style: .light)
        assertColor(Theme.muted, equalsHex: 0xCFC7AE, style: .dark)

        assertColor(Theme.line, equalsHex: 0xDDD5C7, style: .light)
        assertColor(Theme.line, equalsHex: 0x444444, style: .dark)

        assertColor(Theme.headerSubtle, equalsHex: 0xCFC7AE, style: .light)
        assertColor(Theme.headerSubtle, equalsHex: 0xCFC7AE, style: .dark)

        assertColor(Theme.accentText, equalsHex: 0x6D0D0D, style: .light)
        assertColor(Theme.accentText, equalsHex: 0xE6C65A, style: .dark)

        assertColor(Theme.notesBackground, equalsHex: 0xFFFDF4, style: .light)
        assertColor(Theme.notesBackground, equalsHex: 0x262626, style: .dark)
    }

    // MARK: - Band colors (spec §3.2)

    func testBandColorsMatchSpec() {
        assertColor(Theme.bandColor(for: "Gray"), equalsHex: 0x9E9E9E)
        assertColor(Theme.bandColor(for: "Pink"), equalsHex: 0xF48FB1)
        assertColor(Theme.bandColor(for: "Red"), equalsHex: 0xE53935)
        assertColor(Theme.bandColor(for: "Purple"), equalsHex: 0x8E24AA)
        assertColor(Theme.bandColor(for: "Yellow"), equalsHex: 0xFDD835)
        assertColor(Theme.bandColor(for: "White"), equalsHex: 0xEEEEEE)
        assertColor(Theme.bandColor(for: "Blue"), equalsHex: 0x1E88E5)
        assertColor(Theme.bandColor(for: "Orange"), equalsHex: 0xFB8C00)
        assertColor(Theme.bandColor(for: "Green"), equalsHex: 0x43A047)
    }

    func testBandColorFallsBackToGrayForUnknownNames() {
        assertColor(Theme.bandColor(for: "Brown"), equalsHex: 0x9E9E9E)
    }

    func testBandColorMatchesFixtureNames() {
        // The synthetic fixture's invented bands resolve by substring,
        // as the spec requires (Testred/Testblue/Testgreen are the
        // only colors the app shows until Phase 7).
        assertColor(Theme.bandColor(for: "Testred"), equalsHex: 0xE53935)
        assertColor(Theme.bandColor(for: "Testblue"), equalsHex: 0x1E88E5)
        assertColor(Theme.bandColor(for: "Testgreen"), equalsHex: 0x43A047)
    }

    func testOnBandForegroundsMatchSpec() {
        // Spec §3.2: white text only on Purple; black on every other
        // band (the higher-contrast pairing in each case).
        assertColor(Theme.onBandColor(for: "Purple"), equalsHex: 0xFFFFFF)
        for name in ["Gray", "Pink", "Red", "Yellow", "White", "Blue", "Orange", "Green"] {
            assertColor(Theme.onBandColor(for: name), equalsHex: 0x000000)
        }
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
        // RECORD label (white on maroon) is normal text: >= 4.5:1.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.maroon), 4.5)
        // CARDIAC ARREST label (white on arrestRed) is large text:
        // >= 3:1 per spec §9.6.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.arrestRed), 3.0)
    }

    func testHeaderTextContrastMeetsAA() {
        // Both branding lines sit on the black header band.
        XCTAssertGreaterThanOrEqual(contrastRatio(.white, Theme.black), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.headerSubtle, Theme.black), 4.5)
        XCTAssertGreaterThanOrEqual(contrastRatio(Theme.goldLight, Theme.black), 4.5)
    }
}
