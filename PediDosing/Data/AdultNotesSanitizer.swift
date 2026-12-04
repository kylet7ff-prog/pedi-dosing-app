//
//  AdultNotesSanitizer.swift
//  PediDosing
//
//  Kyle's notes rule (2026-12-03, applied to both preview copies
//  that evening): a note that says no concentration is on the
//  sheet can be removed from the notes. Statements of an actual
//  printed concentration ("Concentration as printed: 50 mg/ml")
//  are clinical content and always stay.
//
//  Applied at load time in AdultGuideStore, so the bundled JSON
//  stays byte-identical to the verified extraction while the app
//  never displays the absence statements. A statement that is a
//  whole sentence is removed whole; one embedded as a clause in a
//  longer note is trimmed, keeping the rest of the note.
//

import Foundation

enum AdultNotesSanitizer {

    static func cleaned(_ notes: String) -> String {
        var result = notes

        // "…titrate to a BP > 90. Concentration not stated in that
        // box (printed only as "10 mcg (1 ml)"); no mixing
        // instructions printed on this sheet." — the absence clause
        // is a sentence fragment ending at the semicolon; what
        // follows it becomes the start of a sentence and is
        // capitalized, exactly as the preview cleanup left it.
        if let range = result.range(
            of: #"Concentration not stated in that box \(printed only as "[^"]*"\);\s*"#,
            options: .regularExpression
        ) {
            let precededBySentenceBreak = result[..<range.lowerBound].hasSuffix(". ")
            var replacement = precededBySentenceBreak ? ". " : ""
            if range.upperBound < result.endIndex {
                replacement += result[range.upperBound].uppercased()
            }
            let start = precededBySentenceBreak
                ? result.index(range.lowerBound, offsetBy: -2)
                : range.lowerBound
            let end = range.upperBound < result.endIndex
                ? result.index(after: range.upperBound)
                : range.upperBound
            result.replaceSubrange(start..<end, with: replacement)
        }

        // "Printed as "Push Dose Epi"; no concentration stated on
        // this sheet." / "Printed as "D-10"; no other concentration
        // stated." — a trailing absence clause after a semicolon
        // collapses to the sentence's period.
        result = result.replacingOccurrences(
            of: #";\s*no (other )?concentration stated on this sheet\."#,
            with: ".",
            options: .regularExpression
        )
        result = result.replacingOccurrences(
            of: #";\s*no other concentration stated\."#,
            with: ".",
            options: .regularExpression
        )

        // "…the name is not spelled out and no concentration is
        // stated." — trailing clause inside a longer sentence.
        result = result.replacingOccurrences(
            of: #"\s*and no concentration is stated"#,
            with: "",
            options: .regularExpression
        )

        // "No concentration stated on the sheet." — a whole
        // sentence, wherever it sits in the note.
        result = result.replacingOccurrences(
            of: #"\s*No concentration stated on the sheet\."#,
            with: "",
            options: .regularExpression
        )

        // Tidy any spacing the removals left behind.
        result = result.replacingOccurrences(
            of: #"\s+"#,
            with: " ",
            options: .regularExpression
        )
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
