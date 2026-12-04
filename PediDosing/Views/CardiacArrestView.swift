//
//  CardiacArrestView.swift
//  PediDosing
//
//  Cardiac arrest for one color (Task 3.5): the color's arrest
//  medications with dose and draw-up volume, then — only when the
//  guide carries defibrillation settings for the color — a
//  Defibrillation section with the first and subsequent shock texts.
//  No defib entry for the color means the section is omitted
//  entirely: placeholder joules are never shown. Medication record
//  buttons append the displayed dose with the exact tap time to the
//  current call log (Task 4.2). Defibrillation shocks have no
//  record buttons (Kyle, 2026-12-03, superseding Task 4.4): shocks
//  are automatically recorded on the heart monitor, so the section
//  shows the joules only. Colors and type
//  come from Theme (Task 6.1): the Defibrillation section is the
//  spec §6.4 dark panel — black rows, goldLight labels, white joules.
//  Task 6.2 brought every RECORD button on this screen to the
//  spec §6.2/§9.1 treatment: full width, 56 pt minimum, named
//  VoiceOver labels (spec §9.3).
//  The arrest timer (Kyle amendments, 2026-12-03) opens the
//  screen: a running elapsed timer that starts automatically when
//  the view opens (no Start tap; leaving pauses it and re-entering
//  resumes from the same elapsed time; Stop remains for a manual
//  stop, after which Start restarts it from zero) and voices
//  "Charge monitor" through the device speaker — first at 1:45
//  elapsed, then every 2 minutes — via ArrestTimer
//  (Services/ArrestTimer.swift). The timer's Stop and
//  Start/restart controls are hold-to-activate (Kyle, 2026-12-03):
//  each needs a one-second press-and-hold, so a stray touch
//  mid-arrest can't stop or reset the clock — a quick tap does
//  nothing. See HoldToActivateButton below.
//

import SwiftUI

struct CardiacArrestView: View {

    let color: ColorBand

    @Environment(GuideStore.self) private var guideStore
    @Environment(LogStore.self) private var logStore
    @State private var lastRecordedAt: Date?
    @State private var arrestTimer = ArrestTimer(speaker: SpeechAnnouncer())

    /// One-second ticks driving the arrest timer while this view is
    /// on screen; the timer itself computes elapsed from the clock,
    /// so a throttled tick can never drift the announcements.
    private let timerTicks = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(arrestTimer.elapsedText)
                        .font(Theme.Typography.volumeHero)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("arrestTimerDisplay")
                        .accessibilityLabel("Arrest timer \(arrestTimer.elapsedText)")
                    if arrestTimer.isRunning {
                        HoldToActivateButton(
                            title: "STOP",
                            identifier: "arrestTimerStopButton",
                            label: "Stop arrest timer"
                        ) {
                            arrestTimer.stop()
                        }
                    } else {
                        HoldToActivateButton(
                            title: "START",
                            identifier: "arrestTimerStartButton",
                            label: "Start arrest timer"
                        ) {
                            arrestTimer.start()
                        }
                    }
                }
                .frame(minHeight: 56)
            } header: {
                Text("Arrest Timer")
                    .font(Theme.Typography.sectionTitle)
                    .foregroundStyle(Theme.accentText)
            }
            if let lastRecordedAt {
                Section {
                    Text("Recorded \(lastRecordedAt.formatted(date: .omitted, time: .standard))")
                        .font(Theme.Typography.rowTitle)
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("recordConfirmation")
                }
            }
            Section {
                ForEach(arrestDoses, id: \.medication.name) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.medication.name)
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.ink)
                        Text(entry.dose.doseText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(Theme.ink)
                        if let volumeText = entry.dose.volumeText {
                            Text("Draw up \(volumeText)")
                                .font(Theme.Typography.body)
                                .foregroundStyle(Theme.muted)
                        }
                        Button("RECORD") {
                            recordMedication(entry)
                        }
                        .buttonStyle(.plain)
                        .font(Theme.Typography.recordButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.maroon, in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityIdentifier("recordDoseButton")
                        .accessibilityLabel("Record \(entry.medication.name)")
                    }
                    .frame(minHeight: 56)
                }
            } header: {
                Text("Cardiac Arrest Medications")
                    .font(Theme.Typography.sectionTitle)
                    .foregroundStyle(Theme.accentText)
            }
            if let defib {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("First shock")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.goldLight)
                        Text(defib.firstShockText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(.white)
                    }
                    .frame(minHeight: 56)
                    .listRowBackground(Theme.black)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Subsequent shocks")
                            .font(Theme.Typography.rowTitle)
                            .foregroundStyle(Theme.goldLight)
                        Text(defib.subsequentShockText)
                            .font(Theme.Typography.volume)
                            .foregroundStyle(.white)
                    }
                    .frame(minHeight: 56)
                    .listRowBackground(Theme.black)
                } header: {
                    Text("Defibrillation")
                        .font(Theme.Typography.sectionTitle)
                        .foregroundStyle(Theme.accentText)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .navigationTitle("Cardiac Arrest")
        .onReceive(timerTicks) { _ in
            arrestTimer.tick()
        }
        .onAppear {
            // Auto-start (Kyle, 2026-12-03): selecting cardiac
            // arrest starts the clock — no Start tap. Re-entering
            // after leaving resumes the paused clock from the
            // elapsed time it had when the view was left (Kyle
            // refinement, 2026-12-03); a fresh zero start happens
            // only on the first appearance or after a manual stop.
            // The Start control below is only reached after a
            // manual stop, where it restarts the timer from zero.
            if arrestTimer.isPaused {
                arrestTimer.resume()
            } else if !arrestTimer.isRunning {
                arrestTimer.start()
            }
        }
        .onDisappear {
            // Leaving the arrest view pauses the clock; the
            // elapsed time is preserved for the resume above.
            arrestTimer.pause()
        }
    }

    /// (medication, dose) pairs for this color's cardiac arrest doses,
    /// in guide order.
    private var arrestDoses: [(medication: Medication, dose: MedicationDose)] {
        guideStore.current.medications.compactMap { medication in
            medication.doses
                .first { $0.colorName == color.colorName && $0.isCardiacArrest }
                .map { (medication: medication, dose: $0) }
        }
    }

    /// The guide's defibrillation settings for this color, if it
    /// carries any. Absence hides the whole Defibrillation section.
    private var defib: DefibSettings? {
        guideStore.current.defib.first { $0.colorName == color.colorName }
    }

    /// Records an arrest medication's displayed dose against the
    /// current call, starting a new call first if none is active.
    /// One tap is one record — repeat doses record repeatedly, with
    /// no deduplication and no confirmation dialog. A failed write
    /// shows no confirmation; recording never interrupts the arrest
    /// flow with an error dialog.
    private func recordMedication(_ entry: (medication: Medication, dose: MedicationDose)) {
        if logStore.currentLog == nil {
            logStore.startNewCall()
        }
        let record = InterventionRecord(
            id: UUID(),
            timestamp: Date(),
            kind: .medication,
            colorName: color.colorName,
            medicationName: entry.medication.name,
            doseText: entry.dose.doseText,
            volumeText: entry.dose.volumeText,
            joulesText: nil
        )
        do {
            try logStore.append(record)
            lastRecordedAt = record.timestamp
        } catch {
            // No confirmation is shown; see the note above.
        }
    }

}

/// A full-width action control in the §6.2 RECORD-button treatment
/// (maroon fill, white `recordButton` label, corner radius 10,
/// 56 pt minimum height) that fires only after a one-second
/// press-and-hold (Kyle, 2026-12-03) — the arrest timer's Stop and
/// Start/restart controls use it so a stray touch mid-arrest can't
/// stop or reset the clock. A quick tap does nothing.
///
/// While the hold is in progress, a `red` fill — the §6.2 pressed
/// color — sweeps across the button over the hold second, so the
/// user sees the hold registering; releasing early sweeps it back
/// and nothing fires.
///
/// VoiceOver: the control is a button-trait element with an
/// explicit accessibility action, so VoiceOver activation
/// (double-tap) fires the action through the standard activation
/// path — no hold is required there, because VoiceOver activation
/// is deliberate by nature. The hint states the touch path.
private struct HoldToActivateButton: View {

    let title: String
    let identifier: String
    let label: String
    let action: () -> Void

    /// 0 = untouched, 1 = hold complete. Animates linearly over
    /// the one-second hold while pressed; resets on release.
    @State private var holdProgress: CGFloat = 0

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.maroon)
            GeometryReader { geometry in
                Rectangle()
                    .fill(Theme.red)
                    .frame(width: geometry.size.width * holdProgress)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            Text(title)
                .font(Theme.Typography.recordButton)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .onLongPressGesture(minimumDuration: 1, maximumDistance: 50) {
            action()
        } onPressingChanged: { pressing in
            if pressing {
                withAnimation(.linear(duration: 1)) {
                    holdProgress = 1
                }
            } else {
                withAnimation(.easeOut(duration: 0.15)) {
                    holdProgress = 0
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(label)
        .accessibilityHint("Touch and hold for one second to activate.")
        .accessibilityAction {
            action()
        }
    }
}
