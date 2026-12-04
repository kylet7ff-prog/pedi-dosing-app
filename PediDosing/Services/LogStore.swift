//
//  LogStore.swift
//  PediDosing
//
//  Owns the per-call intervention logs (Task 4.1): one JSON file per
//  call in the store's directory. Appends write through to disk
//  immediately — a crash mid-call must not lose a recorded
//  intervention. One log is the current call; starting a new call
//  ends it, and the ended log stays on disk for review or deletion.
//

import Foundation
import Observation

@Observable
final class LogStore {

    private(set) var currentLog: CallLog?

    private let directory: URL

    init(directory: URL) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// Starts a new call: the new empty log becomes current (the
    /// previous current log, if any, is already persisted and remains
    /// available via `allLogs()`), and its file is written at once so
    /// the call exists on disk from the start.
    @discardableResult
    func startNewCall() -> CallLog {
        let log = CallLog(id: UUID(), startedAt: Date(), records: [])
        currentLog = log
        try? persist(log)
        return log
    }

    /// Resumes the in-progress call after a relaunch (Task 4.5): the
    /// most recently started log on disk becomes current again, so a
    /// call interrupted by a relaunch continues as the same call
    /// instead of the next record silently starting a fresh one. No
    /// logs on disk → no current call. Never throws; files that fail
    /// to decode are skipped by `allLogs()` and cannot block this.
    func restoreCurrentLog() {
        currentLog = (try? allLogs())?.first
    }

    /// Appends a record to the current call and writes the updated log
    /// through to disk before returning. Throws when no call is
    /// active — callers start one first (Task 4.2).
    func append(_ record: InterventionRecord) throws {
        guard var log = currentLog else {
            throw CocoaError(.fileNoSuchFile)
        }
        log.records.append(record)
        try persist(log)
        currentLog = log
    }

    /// Every log on disk, most recently started first. Files that fail
    /// to decode are skipped rather than failing the whole list.
    func allLogs() throws -> [CallLog] {
        let urls = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        let decoder = JSONDecoder()
        return urls
            .filter { $0.pathExtension == "json" }
            .compactMap { try? decoder.decode(CallLog.self, from: Data(contentsOf: $0)) }
            .sorted { $0.startedAt > $1.startedAt }
    }

    /// Deletes one log's file. Deleting the current call clears it.
    func deleteLog(id: UUID) throws {
        try FileManager.default.removeItem(at: fileURL(for: id))
        if currentLog?.id == id {
            currentLog = nil
        }
    }

    private func persist(_ log: CallLog) throws {
        let data = try JSONEncoder().encode(log)
        try data.write(to: fileURL(for: log.id), options: [.atomic])
    }

    private func fileURL(for id: UUID) -> URL {
        directory.appendingPathComponent("\(id.uuidString).json")
    }
}
