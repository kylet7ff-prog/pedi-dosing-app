//
//  PediDosingApp.swift
//  PediDosing
//
//  App entry point. Constructs the guide store, loads the active guide
//  (persisted update if one validates, otherwise bundled — Task 2.4),
//  and fires the guide update check in a detached task (Task 2.3) so it
//  can never block or delay the UI — the UI reads only GuideStore,
//  injected into the environment here (Task 3.1).
//

import SwiftUI

@main
struct PediDosingApp: App {

    private let guideStore: GuideStore

    init() {
        let store = GuideStore(storageURL: Self.guideStorageURL())
        store.loadInitialGuide()
        guideStore = store

        let updateService = GuideUpdateService(source: RemoteGuideSource(), store: store)
        Task.detached {
            _ = await updateService.checkForUpdate()
        }
    }

    var body: some Scene {
        WindowGroup {
            HomeColorListView()
                .environment(guideStore)
        }
    }

    private static func guideStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("guide-current.json")
    }
}
