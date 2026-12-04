//
//  CallLogView.swift
//  PediDosing
//
//  One call's recorded interventions in time order (Task 4.3):
//  time, medication or shock, dose, and volume or joules.
//  Defibrillation records render distinctly — ⚡, joules, time
//  (Task 4.4). Reached with no argument it tracks the store's
//  current call and offers Start New Call; reached from Past Calls
//  with a specific log it shows that ended call. Below the records,
//  the export actions (Task 5.3): NEMSIS XML and the plain-text
//  timeline, each shared as a file via the iOS share sheet. Colors
//  and type come from Theme (Task 6.1, spec §3–§4, §7.5).
//

import SwiftUI
import UniformTypeIdentifiers

/// One log export as a shareable file (Task 5.3), used by
/// CallLogView and PastLogsView. The export text is generated when
/// the share is prepared and written to a temp file then — nothing
/// is exported until the user asks, and nothing leaves the device
/// except via the share sheet the user drives.
struct LogExportFile: Transferable {
    let content: String
    let fileName: String

    static func nemsis(for log: CallLog) -> LogExportFile {
        LogExportFile(content: NEMSISExporter().xml(for: log), fileName: "call-log.xml")
    }

    static func timeline(for log: CallLog) -> LogExportFile {
        LogExportFile(content: TimelineExporter().text(for: log), fileName: "call-log.txt")
    }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .data) { file in
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(file.fileName)
            try file.content.write(to: url, atomically: true, encoding: .utf8)
            return SentTransferredFile(url)
        }
    }
}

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
                        .foregroundStyle(Theme.muted)
                        .accessibilityIdentifier("noRecordsText")
                } else {
                    ForEach(log.records) { record in
                        recordRow(record)
                    }
                }
                Section {
                    ShareLink(
                        item: LogExportFile.nemsis(for: log),
                        preview: SharePreview("NEMSIS XML")
                    ) {
                        Label("Export NEMSIS XML", systemImage: "doc.text")
                            .foregroundStyle(Theme.ink)
                            .frame(minHeight: 56)
                    }
                    .accessibilityIdentifier("exportNEMSISButton")
                    ShareLink(
                        item: LogExportFile.timeline(for: log),
                        preview: SharePreview("Timeline")
                    ) {
                        Label("Export Timeline", systemImage: "list.bullet")
                            .foregroundStyle(Theme.ink)
                            .frame(minHeight: 56)
                    }
                    .accessibilityIdentifier("exportTimelineButton")
                }
            } else {
                Text("No active call")
                    .foregroundStyle(Theme.muted)
                    .accessibilityIdentifier("noRecordsText")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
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
                .font(Theme.Typography.rowTitle)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            VStack(alignment: .leading, spacing: 2) {
                switch record.kind {
                case .medication:
                    Text(record.medicationName ?? "Medication")
                        .font(Theme.Typography.rowTitle)
                        .foregroundStyle(Theme.ink)
                    Text(record.doseText)
                        .font(Theme.Typography.body)
                        .foregroundStyle(Theme.ink)
                    if let volumeText = record.volumeText {
                        Text("Draw up \(volumeText)")
                            .font(Theme.Typography.body)
                            .foregroundStyle(Theme.muted)
                    }
                case .defibrillation:
                    Text("⚡ Defibrillation")
                        .font(Theme.Typography.rowTitle)
                        .foregroundStyle(Theme.ink)
                    if let joulesText = record.joulesText {
                        Text(joulesText)
                            .font(Theme.Typography.body)
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
        }
        .frame(minHeight: 56)
    }
}
