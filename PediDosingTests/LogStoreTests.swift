//
//  LogStoreTests.swift
//  PediDosingTests
//
//  Per-call intervention log cases (Task 4.1): one JSON file per call
//  in the store's directory; appends write through to disk immediately
//  so a crash mid-call loses nothing; logs are independent per call.
//  All data is synthetic — invented medication names and "(fake)"
//  dose text, no clinical values.
//

import XCTest
@testable import PediDosing

final class LogStoreTests: XCTestCase {

    private var tempDirectory: URL!

    override func setUpWithError() throws {
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("LogStoreTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let tempDirectory {
            try? FileManager.default.removeItem(at: tempDirectory)
        }
    }

    private func makeStore() -> LogStore {
        LogStore(directory: tempDirectory)
    }

    private func makeRecord(medicationName: String = "Testmed") -> InterventionRecord {
        InterventionRecord(
            id: UUID(),
            timestamp: Date(timeIntervalSince1970: 1_700_000_000),
            kind: .medication,
            colorName: "Testred",
            medicationName: medicationName,
            doseText: "10 mg (fake)",
            volumeText: "10 mL (fake)",
            joulesText: nil
        )
    }

    func testStartNewCallCreatesEmptyLog() throws {
        let store = makeStore()

        let log = store.startNewCall()

        XCTAssertEqual(store.currentLog, log)
        XCTAssertTrue(log.records.isEmpty)
        let all = try store.allLogs()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.id, log.id)
    }

    func testAppendPersistsRecord() throws {
        let store = makeStore()
        let log = store.startNewCall()
        let record = makeRecord()

        try store.append(record)

        XCTAssertEqual(store.currentLog?.records, [record])

        // A fresh store over the same directory sees the record:
        // the append reached disk, not just memory.
        let reloaded = try makeStore().allLogs()
        XCTAssertEqual(reloaded.count, 1)
        XCTAssertEqual(reloaded.first?.id, log.id)
        XCTAssertEqual(reloaded.first?.records, [record])
    }

    func testDeleteRemovesLog() throws {
        let store = makeStore()
        let log = store.startNewCall()
        try store.append(makeRecord())

        try store.deleteLog(id: log.id)

        XCTAssertNil(store.currentLog)
        XCTAssertTrue(try store.allLogs().isEmpty)
        let fileURL = tempDirectory.appendingPathComponent("\(log.id.uuidString).json")
        XCTAssertFalse(FileManager.default.fileExists(atPath: fileURL.path))
    }

    func testLogsAreSeparatePerCall() throws {
        let store = makeStore()

        let first = store.startNewCall()
        let firstRecord = makeRecord(medicationName: "Testmed")
        try store.append(firstRecord)

        let second = store.startNewCall()
        let secondRecord = makeRecord(medicationName: "Testdrug")
        try store.append(secondRecord)

        XCTAssertEqual(store.currentLog?.id, second.id)
        let all = try store.allLogs()
        XCTAssertEqual(all.count, 2)
        XCTAssertEqual(all.first { $0.id == first.id }?.records, [firstRecord])
        XCTAssertEqual(all.first { $0.id == second.id }?.records, [secondRecord])
    }

    // Task 4.5: a relaunch mid-call resumes the in-progress call —
    // its records are already on disk (appends write through), so a
    // fresh store over the same directory restores it as current
    // instead of the next record silently starting a new call.
    func testRestoreCurrentLogResumesInProgressCall() throws {
        let store = makeStore()
        let log = store.startNewCall()
        let record = makeRecord()
        try store.append(record)

        let relaunched = makeStore()
        XCTAssertNil(relaunched.currentLog)
        relaunched.restoreCurrentLog()

        XCTAssertEqual(relaunched.currentLog?.id, log.id)
        XCTAssertEqual(relaunched.currentLog?.records, [record])
    }

    // Task 4.5: with several logs on disk, the most recently started
    // one is the in-progress call that resumes.
    func testRestoreCurrentLogPrefersMostRecentCall() throws {
        let store = makeStore()
        _ = store.startNewCall()
        let latest = store.startNewCall()

        let relaunched = makeStore()
        relaunched.restoreCurrentLog()

        XCTAssertEqual(relaunched.currentLog?.id, latest.id)
    }

    // Task 4.5: no logs on disk → no current call, and no error.
    func testRestoreCurrentLogLeavesNilWhenNoLogsExist() throws {
        let store = makeStore()

        store.restoreCurrentLog()

        XCTAssertNil(store.currentLog)
    }
}
