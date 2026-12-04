//
//  PediDosingApp.swift
//  PediDosing
//
//  App entry point. Constructs the guide store, loads the active guide
//  (persisted update if one validates, otherwise bundled — Task 2.4),
//  and fires the guide update check in a detached task (Task 2.3) so it
//  can never block or delay the UI — the UI reads only GuideStore,
//  injected into the environment here (Task 3.1). The per-call log
//  store (Task 4.1, injected here as deferred from Task 3.1) is
//  injected alongside it, and its in-progress call is restored at
//  launch so a relaunch mid-call resumes the same call (Task 4.5).
//  Phase 9 adds the adult guide store (bundled adult data, loaded
//  and validated at launch the same way) and roots the UI at the
//  landing page (PEDIATRIC / ADULT).
//

import SwiftUI

@main
struct PediDosingApp: App {

    private let guideStore: GuideStore
    private let adultGuideStore: AdultGuideStore
    private let logStore: LogStore

    init() {
        let store = GuideStore(storageURL: Self.guideStorageURL())
        store.loadInitialGuide()
        guideStore = store

        let adultStore = AdultGuideStore()
        try? adultStore.loadBundled()
        adultGuideStore = adultStore

        logStore = LogStore(directory: Self.logsDirectory())
        logStore.restoreCurrentLog()

        let updateService = GuideUpdateService(source: RemoteGuideSource(), store: store)
        Task.detached {
            _ = await updateService.checkForUpdate()
        }
    }

    var body: some Scene {
        WindowGroup {
            LandingView()
                .environment(guideStore)
                .environment(adultGuideStore)
                .environment(logStore)
        }
    }

    private static func guideStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("guide-current.json")
    }

    private static func logsDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("CallLogs", isDirectory: true)
    }
}
