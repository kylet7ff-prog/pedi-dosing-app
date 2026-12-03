//
//  GuideStoreTests.swift
//  PediDosingTests
//
//  Guide store cases (Task 1.4): bundled load, validated swap, and
//  rejection of an invalid candidate keeping the last known guide.
//  All data is the synthetic FIXTURE-0 fixture — no clinical values.
//

import XCTest
@testable import PediDosing

final class GuideStoreTests: XCTestCase {

    private var tempDirectory: URL!
    private var storageURL: URL!

    override func setUpWithError() throws {
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("GuideStoreTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
        storageURL = tempDirectory.appendingPathComponent("guide-current.json")
    }

    override func tearDownWithError() throws {
        if let tempDirectory {
            try? FileManager.default.removeItem(at: tempDirectory)
        }
    }

    private func makeStore() -> GuideStore {
        GuideStore(bundle: Bundle(for: GuideStoreTests.self), storageURL: storageURL)
    }

    func testLoadsBundledFixture() throws {
        let store = makeStore()
        try store.loadBundled()
        XCTAssertEqual(store.current.guideVersion, "FIXTURE-0")
        XCTAssertEqual(store.guideVersion, "FIXTURE-0")
        XCTAssertEqual(store.guideDate, "1970-01-01")
        XCTAssertEqual(store.current.colors.count, 3)
    }

    func testReplaceIfValidSwapsGuide() throws {
        let store = makeStore()
        try store.loadBundled()

        let candidate = GuideDocument(
            guideVersion: "FIXTURE-1",
            guideDate: "1970-01-02",
            colors: [
                ColorBand(colorName: "Testred", minWeightKg: 1.0, maxWeightKg: 2.0, representativeWeightKg: 1.5),
            ],
            medications: [],
            defib: []
        )
        XCTAssertTrue(store.replaceIfValid(candidate))
        XCTAssertEqual(store.current, candidate)
        XCTAssertEqual(store.guideVersion, "FIXTURE-1")

        let persisted = try JSONDecoder().decode(GuideDocument.self, from: Data(contentsOf: storageURL))
        XCTAssertEqual(persisted, candidate)
    }

    // MARK: - Task 2.4: launch loads the persisted guide when one exists

    func testLoadInitialGuideUsesPersistedGuideWhenValid() throws {
        let persisted = GuideDocument(
            guideVersion: "FIXTURE-1",
            guideDate: "1970-01-02",
            colors: [
                ColorBand(colorName: "Testred", minWeightKg: 1.0, maxWeightKg: 2.0, representativeWeightKg: 1.5),
            ],
            medications: [],
            defib: []
        )
        try JSONEncoder().encode(persisted).write(to: storageURL)

        let store = makeStore()
        store.loadInitialGuide()

        XCTAssertEqual(store.current, persisted)
        XCTAssertEqual(store.guideVersion, "FIXTURE-1")
    }

    func testLoadInitialGuideFallsBackToBundledWhenPersistedInvalid() throws {
        let invalid = GuideDocument(
            guideVersion: "",
            guideDate: "",
            colors: [],
            medications: [],
            defib: []
        )
        try JSONEncoder().encode(invalid).write(to: storageURL)

        let store = makeStore()
        store.loadInitialGuide()

        XCTAssertEqual(store.current.guideVersion, "FIXTURE-0")
        XCTAssertEqual(store.current.colors.count, 3)
    }

    func testLoadInitialGuideFallsBackToBundledWhenNoPersistedFile() throws {
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))

        let store = makeStore()
        store.loadInitialGuide()

        XCTAssertEqual(store.current.guideVersion, "FIXTURE-0")
        XCTAssertEqual(store.current.colors.count, 3)
    }

    func testReplaceIfValidRejectsInvalidAndKeepsCurrent() throws {
        let store = makeStore()
        try store.loadBundled()
        let before = store.current

        let invalid = GuideDocument(
            guideVersion: "",
            guideDate: "",
            colors: [],
            medications: [],
            defib: []
        )
        XCTAssertFalse(store.replaceIfValid(invalid))
        XCTAssertEqual(store.current, before)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }
}
