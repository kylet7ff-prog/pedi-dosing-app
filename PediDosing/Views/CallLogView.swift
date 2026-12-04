//
//  CallLogView.swift
//  PediDosing
//
//  One call's recorded interventions in time order (Task 4.3):
//  time, medication or shock, dose, and volume or joules.
//  Defibrillation records render distinctly — ⚡, joules, time
//  (Task 4.4). Reached with no argument it tracks the store's
//  current call and offers Start New Call; reached from Past Calls
//  with a specific log it shows that ended call. Export actions
//  arrive in Phase 5.
//

import SwiftUI

struct CallLogView: View {

    /// The ended log to show, when opened from Past Calls. Nil means
    /// "the store's current call", which updates live as records are
    /// appended and is replaced when a new call starts.
    private let fixedLog: CallLog?

    @Environment(LogStore.self) private var logStore

    init(log: CallLog? = nil) {
        self.fixedLog = log
    }

    var body: some View {
        List {
            if let log = displayedLog {
                if log.records.isEmpty {
                    Text("No interventions recorded yet")
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("noRecordsText")
                } else {
                    ForEach(log.records) { record in
                        recordRow(record)
                    }
                }
            } else {
                Text("No active call")
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("noRecordsText")
            }
        }
        .navigationTitle(isCurrentCall ? "Current Call" : "Call Log")
        .toolbar {
            if isCurrentCall {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Start New Call") {
                        logStore.startNewCall()
                    }
                    .accessibilityIdentifier("startNewCallButton")
                }
            }
        }
    }

    private var isCurrentCall: Bool {
        fixedLog == nil
    }

    private var displayedLog: CallLog? {
        fixedLog ?? logStore.currentLog
    }

    private func recordRow(_ record: InterventionRecord) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(record.timestamp.formatted(date: .omitted, time: .standard))
                .font(.headline)
                .monospacedDigit()
            VStack(alignment: .leading, spacing: 2) {
                switch record.kind {
                case .medication:
                    Text(record.medicationName ?? "Medication")
                        .font(.headline)
                    Text(record.doseText)
                    if let volumeText = record.volumeText {
                        Text("Draw up \(volumeText)")
                            .foregroundStyle(.secondary)
                    }
                case .defibrillation:
                    Text("⚡ Defibrillation")
                        .font(.headline)
                    if let joulesText = record.joulesText {
                        Text(joulesText)
                    }
                }
            }
        }
        .frame(minHeight: 56)
    }
}
