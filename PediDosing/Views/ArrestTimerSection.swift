//
//  ArrestTimerSection.swift
//  PediDosing
//
//  The arrest timer section, shared by the pediatric and adult
//  cardiac arrest views (Phase 9). Extracted from
//  CardiacArrestView, where it was built for Task 8.1 and Kyle's
//  2026-12-03 amendments: a running elapsed timer that starts
//  automatically when the arrest view opens (no Start tap; leaving
//  pauses it and re-entering resumes from the same elapsed time;
//  Stop remains for a manual stop, after which Start restarts it
//  from zero) and voices "Charge monitor" through the device
//  speaker — beep-beep first, then the phrase — first at 1:45
//  elapsed, then every 2 minutes, via ArrestTimer
//  (Services/ArrestTimer.swift). The Stop and Start/restart
//  controls are hold-to-activate: each needs a one-second
//  press-and-hold, so a stray touch mid-arrest can't stop or reset
//  the clock — a quick tap does nothing. Each arrest view owns
//  its own timer instance, as in the previews.
//
//  One deliberate change from the original: the hold-progress
//  sweep fill is `arrestRedDark` instead of `red` — under the
//  unified Phase 9 palette `red` and the button's `maroon` base
//  are the same color, so the old sweep would have been
//  invisible.
//

import SwiftUI

/// The arrest timer section: elapsed readout plus the
/// hold-to-activate Stop / Start controls.
struct ArrestTimerSectionView: View {

    @State private var arrestTimer = ArrestTimer(speaker: SpeechAnnouncer())

    /// One-second ticks driving the arrest timer while this view is
    /// on screen; the timer itself computes elapsed from the clock,
    /// so a throttled tick can never drift the announcements.
    private let timerTicks = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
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
            // The Start control is only reached after a manual
            // stop, where it restarts the timer from zero.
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
}

/// A full-width action control in the §6.2 RECORD-button treatment
/// (maroon fill, white `recordButton` label, corner radius 10,
/// 56 pt minimum height) that fires only after a one-second
/// press-and-hold (Kyle, 2026-12-03) — the arrest timer's Stop and
/// Start/restart controls use it so a stray touch mid-arrest can't
/// stop or reset the clock. A quick tap does nothing.
///
/// While the hold is in progress, a darker fill — the hold sweep —
/// crosses the button over the hold second, so the user sees the
/// hold registering; releasing early sweeps it back and nothing
/// fires.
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
                    .fill(Theme.arrestRedDark)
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
