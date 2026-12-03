//
//  GuideStore.swift
//  PediDosing
//
//  Owns the currently active GuideDocument (Task 1.4): loads the bundled
//  guide at launch and swaps in a validated replacement only on success,
//  keeping the last known guide on any failure.
//

import Foundation
import Observation

@Observable
final class GuideStore {

    private(set) var current: GuideDocument

    var guideVersion: String { current.guideVersion }
    var guideDate: String { current.guideDate }

    private let bundle: Bundle
    private let storageURL: URL
    private let validator = GuideValidator()

    init(bundle: Bundle = .main, storageURL: URL) {
        self.bundle = bundle
        self.storageURL = storageURL
        // Placeholder until loadBundled() runs; never a valid guide.
        self.current = GuideDocument(guideVersion: "", guideDate: "", colors: [], medications: [], defib: [])
    }

    func loadBundled() throws {
        guard let url = bundle.url(forResource: "guide-bundled", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(GuideDocument.self, from: data)
        try validator.validate(decoded)
        current = decoded
    }

    @discardableResult
    func replaceIfValid(_ candidate: GuideDocument) -> Bool {
        do {
            try validator.validate(candidate)
            let data = try JSONEncoder().encode(candidate)
            try data.write(to: storageURL, options: [.atomic])
            current = candidate
            return true
        } catch {
            return false
        }
    }
}
