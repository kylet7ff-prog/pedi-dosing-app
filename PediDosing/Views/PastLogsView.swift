//
//  PastLogsView.swift
//  PediDosing
//
//  Ended call logs, most recent first (Task 4.3): each opens its
//  CallLogView, and each can be deleted — swipe, then confirm.
//  Deletion is the only destructive action in the app and the only
//  one that asks first. The active call is not listed here; it lives
//  under Current Call. Each row's context menu carries the export
//  actions (Task 5.3) — the same exports CallLogView offers for an
//  opened log. Colors and type come from Theme (Task 6.1, spec §7.6).
//

import SwiftUI

struct PastLogsView: View {

    @Environment(LogStore.self) private var logStore
    @State private var logs: [CallLog] = []
    @State private var pendingDeletion: CallLog?
    @State private var confirmingDelete = false

    var body: some View {
        List {
            if logs.isEmpty {
                Text("No past calls")
                    .foregroundStyle(Theme.muted)
            }
            ForEach(logs) { log in
                NavigationLink {
                    CallLogView(log: log)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(log.startedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.ink)
                        Text("\(log.records.count) record\(log.records.count == 1 ? "" : "s")")
                            .font(Theme.Typography.secondary)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(minHeight: 56)
                }
                .swipeActions(edge: .trailing) {
                    Button("Delete", role: .destructive) {
                        pendingDeletion = log
                        confirmingDelete = true
                    }
                }
                .contextMenu {
                    ShareLink(
                        item: LogExportFile.nemsis(for: log),
                        preview: SharePreview("NEMSIS XML")
                    ) {
                        Label("Export NEMSIS XML", systemImage: "doc.text")
                    }
                    ShareLink(
                        item: LogExportFile.timeline(for: log),
                        preview: SharePreview("Timeline")
                    ) {
                        Label("Export Timeline", systemImage: "list.bullet")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .navigationTitle("Past Calls")
        .onAppear { reload() }
        .confirmationDialog(
            "Delete this call log?",
            isPresented: $confirmingDelete
        ) {
            Button("Delete", role: .destructive) {
                if let pendingDeletion {
                    delete(pendingDeletion)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently removes the log from this device.")
        }
    }

    /// Past = every log on disk except the active call.
    private func reload() {
        let all = (try? logStore.allLogs()) ?? []
        logs = all.filter { $0.id != logStore.currentLog?.id }
    }

    private func delete(_ log: CallLog) {
        try? logStore.deleteLog(id: log.id)
        pendingDeletion = nil
        reload()
    }
}
