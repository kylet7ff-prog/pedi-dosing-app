//
//  PastLogsView.swift
//  PediDosing
//
//  Ended call logs, most recent first (Task 4.3): each opens its
//  CallLogView, and each can be deleted — swipe, then confirm.
//  Deletion is the only destructive action in the app and the only
//  one that asks first. The active call is not listed here; it lives
//  under Current Call. Export actions arrive in Phase 5.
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
                    .foregroundStyle(.secondary)
            }
            ForEach(logs) { log in
                NavigationLink {
                    CallLogView(log: log)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(log.startedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.headline)
                        Text("\(log.records.count) record\(log.records.count == 1 ? "" : "s")")
                            .foregroundStyle(.secondary)
                    }
                    .frame(minHeight: 56)
                }
                .swipeActions(edge: .trailing) {
                    Button("Delete", role: .destructive) {
                        pendingDeletion = log
                        confirmingDelete = true
                    }
                }
            }
        }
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
