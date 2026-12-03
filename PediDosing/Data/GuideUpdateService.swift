//
//  GuideUpdateService.swift
//  PediDosing
//
//  Guide update check (Task 2.2): fetches the latest guide document from
//  a GuideSource and hands it to GuideStore for validated swap. This is
//  the only part of the app that touches the network, and every failure
//  leaves the active guide untouched (see docs/guide-update-source.md).
//

import Foundation

/// A source the update check can fetch the latest guide document from.
/// Tests drive the service with stubs; the app uses RemoteGuideSource.
protocol GuideSource {
    func fetchLatest() async throws -> GuideDocument
}

/// Errors a GuideSource can throw that the update check maps to a
/// specific outcome. Any other error is treated as "unavailable".
enum GuideSourceError: Error, Equatable {
    /// The source answered, but its payload could not be decoded as a
    /// guide document.
    case malformedData
    /// The source did not answer within the update check's timeout.
    case timedOut
}

enum UpdateOutcome: Equatable {
    case upToDate
    case updated(toVersion: String)
    case unavailable
    case invalidData
}

/// The single URL the update check polls: the hosted mirror of the guide
/// document (decision in docs/guide-update-source.md). Hosting is not
/// provisioned yet, so until that one constant is replaced this is the
/// RFC 2606 `.invalid` placeholder, which never resolves — every check
/// ends `.unavailable` and the bundled guide stays active.
enum GuideUpdateEndpoint {
    static let url = URL(string: "https://guide.pedidosing.invalid/guide.json")!
}

/// Fetches the hosted mirror guide document over HTTPS.
struct RemoteGuideSource: GuideSource {

    let url: URL

    init(url: URL = GuideUpdateEndpoint.url) {
        self.url = url
    }

    func fetchLatest() async throws -> GuideDocument {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        do {
            return try JSONDecoder().decode(GuideDocument.self, from: data)
        } catch {
            throw GuideSourceError.malformedData
        }
    }
}

struct GuideUpdateService {

    let source: GuideSource
    let store: GuideStore

    /// How long a check waits for the source before giving up as
    /// `.unavailable` (Task 2.3). The check must never hang the app.
    var timeoutNanoseconds: UInt64 = 10_000_000_000

    /// Checks the source once. Never throws: every failure mode is one of
    /// the UpdateOutcome cases, and on any failure the store keeps the
    /// last known guide.
    func checkForUpdate() async -> UpdateOutcome {
        let candidate: GuideDocument
        do {
            candidate = try await fetchLatestWithTimeout()
        } catch let error as GuideSourceError {
            switch error {
            case .malformedData:
                return .invalidData
            case .timedOut:
                return .unavailable
            }
        } catch {
            return .unavailable
        }

        guard isApplicable(candidate, over: store.current) else {
            return .upToDate
        }
        return store.replaceIfValid(candidate)
            ? .updated(toVersion: candidate.guideVersion)
            : .invalidData
    }

    /// Races the source against the timeout. Whichever finishes first
    /// decides; the loser is cancelled. A source that never answers
    /// surfaces as GuideSourceError.timedOut.
    private func fetchLatestWithTimeout() async throws -> GuideDocument {
        try await withThrowingTaskGroup(of: GuideDocument.self) { group in
            group.addTask {
                try await source.fetchLatest()
            }
            group.addTask {
                try await Task.sleep(nanoseconds: timeoutNanoseconds)
                throw GuideSourceError.timedOut
            }
            guard let document = try await group.next() else {
                throw GuideSourceError.timedOut
            }
            group.cancelAll()
            return document
        }
    }

    /// Update semantics from docs/guide-update-source.md: identical
    /// version + date is not an update; a strictly older dated document
    /// is ignored (never downgrade); anything else is applied if it
    /// validates.
    private func isApplicable(_ candidate: GuideDocument, over current: GuideDocument) -> Bool {
        if candidate.guideVersion == current.guideVersion,
           candidate.guideDate == current.guideDate {
            return false
        }
        if candidate.guideDate < current.guideDate {
            return false
        }
        return true
    }
}
