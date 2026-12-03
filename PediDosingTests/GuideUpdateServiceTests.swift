//
//  GuideUpdateServiceTests.swift
//  PediDosingTests
//
//  Guide update service cases (Task 2.2): newer / same / unreachable /
//  malformed sources, driven entirely by a stub GuideSource.
//  All data is synthetic FIXTURE data — no clinical values.
//

import XCTest
@testable import PediDosing

final class GuideUpdateServiceTests: XCTestCase {

    private var tempDirectory: URL!
    private var storageURL: URL!

    override func setUpWithError() throws {
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("GuideUpdateServiceTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
        storageURL = tempDirectory.appendingPathComponent("guide-current.json")
    }

    override func tearDownWithError() throws {
        if let tempDirectory {
            try? FileManager.default.removeItem(at: tempDirectory)
        }
    }

    /// A GuideSource that returns or throws exactly what it was given.
    private struct StubSource: GuideSource {
        let result: Result<GuideDocument, Error>
        func fetchLatest() async throws -> GuideDocument {
            try result.get()
        }
    }

    /// A GuideSource that would only answer after a minute. Its sleep is
    /// cancellation-cooperative, like URLSession's async calls.
    private struct HangingSource: GuideSource {
        let document: GuideDocument
        func fetchLatest() async throws -> GuideDocument {
            try await Task.sleep(nanoseconds: 60_000_000_000)
            return document
        }
    }

    private func makeLoadedStore() throws -> GuideStore {
        let store = GuideStore(bundle: Bundle(for: GuideUpdateServiceTests.self), storageURL: storageURL)
        try store.loadBundled()
        return store
    }

    /// A structurally valid document newer than the FIXTURE-0 fixture.
    private func newerDocument() -> GuideDocument {
        GuideDocument(
            guideVersion: "FIXTURE-1",
            guideDate: "1970-01-02",
            colors: [
                ColorBand(colorName: "Testred", minWeightKg: 1.0, maxWeightKg: 2.0, representativeWeightKg: 1.5),
            ],
            medications: [],
            defib: []
        )
    }

    /// A document with a newer version/date that fails structural
    /// validation (no colors).
    private func invalidNewerDocument() -> GuideDocument {
        GuideDocument(
            guideVersion: "FIXTURE-9",
            guideDate: "1970-01-09",
            colors: [],
            medications: [],
            defib: []
        )
    }

    func testNewerVersionUpdates() async throws {
        let store = try makeLoadedStore()
        let newer = newerDocument()
        let service = GuideUpdateService(source: StubSource(result: .success(newer)), store: store)

        let outcome = await service.checkForUpdate()

        XCTAssertEqual(outcome, .updated(toVersion: "FIXTURE-1"))
        XCTAssertEqual(store.current, newer)
        let persisted = try JSONDecoder().decode(GuideDocument.self, from: Data(contentsOf: storageURL))
        XCTAssertEqual(persisted, newer)
    }

    func testSameVersionIsUpToDate() async throws {
        let store = try makeLoadedStore()
        let service = GuideUpdateService(source: StubSource(result: .success(store.current)), store: store)

        let outcome = await service.checkForUpdate()

        XCTAssertEqual(outcome, .upToDate)
        XCTAssertEqual(store.current.guideVersion, "FIXTURE-0")
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }

    func testUnreachableSourceIsUnavailable() async throws {
        let store = try makeLoadedStore()
        let before = store.current
        let service = GuideUpdateService(
            source: StubSource(result: .failure(URLError(.notConnectedToInternet))),
            store: store
        )

        let outcome = await service.checkForUpdate()

        XCTAssertEqual(outcome, .unavailable)
        XCTAssertEqual(store.current, before)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }

    func testMalformedUpdateIsInvalidDataAndKeepsCurrent() async throws {
        let store = try makeLoadedStore()
        let before = store.current
        let service = GuideUpdateService(source: StubSource(result: .success(invalidNewerDocument())), store: store)

        let outcome = await service.checkForUpdate()

        XCTAssertEqual(outcome, .invalidData)
        XCTAssertEqual(store.current, before)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }

    func testMalformedPayloadIsInvalidData() async throws {
        let store = try makeLoadedStore()
        let before = store.current
        let service = GuideUpdateService(
            source: StubSource(result: .failure(GuideSourceError.malformedData)),
            store: store
        )

        let outcome = await service.checkForUpdate()

        XCTAssertEqual(outcome, .invalidData)
        XCTAssertEqual(store.current, before)
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }

    func testCheckForUpdateCompletesWithHangingSource() async throws {
        let store = try makeLoadedStore()
        let before = store.current
        let service = GuideUpdateService(
            source: HangingSource(document: newerDocument()),
            store: store,
            timeoutNanoseconds: 200_000_000
        )

        let started = Date()
        let outcome = await service.checkForUpdate()
        let elapsed = Date().timeIntervalSince(started)

        XCTAssertEqual(outcome, .unavailable)
        XCTAssertEqual(store.current, before)
        XCTAssertLessThan(elapsed, 10, "check must give up at the timeout, not wait for the source")
        XCTAssertFalse(FileManager.default.fileExists(atPath: storageURL.path))
    }
}
