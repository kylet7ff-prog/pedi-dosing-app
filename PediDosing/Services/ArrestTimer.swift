//
//  ArrestTimer.swift
//  PediDosing
//
//  The cardiac arrest timer (Kyle amendment, 2026-12-03): a running
//  elapsed timer for the arrest view that voices "Charge monitor"
//  through the device speaker — first at 1:45 elapsed, then every
//  2 minutes (3:45, 5:45, …), i.e. 15 seconds before each 2-minute
//  rhythm check, for as long as the timer runs. Kyle: "Start the
//  first 'charge monitor' at 1:45 then every 2 minutes from there."
//  Each cue is preceded by a beep-beep alert (Kyle, 2026-12-03):
//  the bundled beep-beep.mp3 plays first and the spoken phrase
//  starts when the beeps finish; a beep failure never blocks the
//  spoken cue.
//
//  The schedule and the speech sit behind small abstractions so the
//  timing is unit-tested with a fake clock and a fake speaker:
//  `ArrestAnnouncementSchedule` is pure arithmetic, `ArrestTimer`
//  owns the run state against an injected clock, and `ArrestSpeaker`
//  is the speech seam — `SpeechAnnouncer` is the real one, backed by
//  AVSpeechSynthesizer over a playback audio session.
//

import AVFoundation
import Foundation
import Observation

/// The "Charge monitor" announcement schedule: first announcement
/// at 105 s elapsed (1:45), then one every 120 s (3:45, 5:45, …).
/// Pure arithmetic — no clock, no side effects.
enum ArrestAnnouncementSchedule {

    /// Seconds from timer start to the first announcement (1:45).
    static let firstAnnouncementSeconds = 105

    /// Seconds between announcements after the first (2:00).
    static let announcementIntervalSeconds = 120

    /// The exact words spoken at each announcement — Kyle's wording.
    static let announcementText = "Charge monitor"

    /// The volume every announcement is spoken at: 1.0, the
    /// AVSpeechUtterance maximum, pinned by Kyle so a cue is never
    /// quieter than the API allows. (Utterance volume is relative
    /// to the device's hardware volume, which no app can override.)
    static let announcementVolume: Float = 1.0

    /// The elapsed second at which announcement `index` (0-based)
    /// is due: 105, 225, 345, …
    static func announcementTime(index: Int) -> Int {
        firstAnnouncementSeconds + index * announcementIntervalSeconds
    }

    /// Every announcement time due at or before `elapsedSeconds`,
    /// in order. Empty before the first announcement.
    static func announcementTimes(upTo elapsedSeconds: Int) -> [Int] {
        guard elapsedSeconds >= firstAnnouncementSeconds else { return [] }
        let count = (elapsedSeconds - firstAnnouncementSeconds) / announcementIntervalSeconds + 1
        return (0..<count).map(announcementTime(index:))
    }
}

/// The speech seam for arrest announcements. The view's timer talks
/// only to this protocol; tests substitute a recording fake.
protocol ArrestSpeaker {
    /// Prepares the output path for announcements (the real
    /// announcer configures and activates its audio session here).
    func beginAnnouncements()
    /// Plays the beep-beep alert that precedes each spoken cue and
    /// calls `completion` when the beeps finish, so the spoken
    /// phrase starts as the beeps end. The completion is called
    /// exactly once, always — including when the beep clip is
    /// missing or fails to play — so a beep problem can never
    /// delay or block the spoken announcement.
    func playAlertBeeps(completion: @escaping () -> Void)
    /// Speaks `text` aloud through the device speaker at
    /// `volume` (0.0–1.0, the AVSpeechUtterance range).
    func speak(_ text: String, volume: Float)
    /// Stops any in-progress speech and releases the output path.
    func endAnnouncements()
}

/// The arrest timer's run state. Driven by `tick()` calls from the
/// view (one per second); elapsed time is always computed from the
/// injected clock against the recorded start, never accumulated,
/// so throttled or missed ticks cannot drift the schedule.
///
/// Start/stop semantics (the simpler behavior, per the amendment):
/// stopping freezes the elapsed display and ends announcements; a
/// fresh Start after a stop resets the timer to zero and restarts
/// the announcement schedule from the beginning.
///
/// Pause/resume semantics (Kyle refinement, 2026-12-03): leaving
/// the arrest view pauses the timer — the elapsed time and the
/// announcement count are preserved — and re-entering resumes from
/// the same elapsed time, matching the preview copies. A fresh
/// zero start happens only on the first Start or after a stop.
@MainActor
@Observable
final class ArrestTimer {

    private(set) var isRunning = false

    /// Elapsed seconds as of the last tick (or the stop). Frozen
    /// while the timer is stopped.
    private(set) var elapsedSeconds = 0

    /// True while the timer is paused by leaving the arrest view:
    /// `elapsedSeconds` and the announcement count are preserved
    /// for `resume()`.
    private(set) var isPaused = false

    private let speaker: ArrestSpeaker
    private let now: () -> Date
    private var startedAt: Date?
    private var announcedCount = 0

    init(speaker: ArrestSpeaker, now: @escaping () -> Date = Date.init) {
        self.speaker = speaker
        self.now = now
    }

    /// The elapsed display text, "M:SS" (e.g. "0:00", "1:45").
    var elapsedText: String {
        String(format: "%d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
    }

    /// Starts (or restarts) the timer from zero and prepares the
    /// speaker for announcements.
    func start() {
        startedAt = now()
        elapsedSeconds = 0
        announcedCount = 0
        isRunning = true
        isPaused = false
        speaker.beginAnnouncements()
    }

    /// Stops the timer: the elapsed display freezes where it is and
    /// no further announcements are spoken. A stop is a reset point
    /// — the timer cannot be resumed from a stop, only restarted
    /// from zero by `start()`.
    func stop() {
        guard isRunning, let startedAt else { return }
        elapsedSeconds = max(0, Int(now().timeIntervalSince(startedAt)))
        isRunning = false
        isPaused = false
        self.startedAt = nil
        speaker.endAnnouncements()
    }

    /// Pauses the timer when the arrest view is left: the elapsed
    /// display freezes and announcements end, but the elapsed time
    /// and the announcement count are preserved so `resume()` can
    /// continue the same run. No-op unless the timer is running.
    func pause() {
        guard isRunning, let startedAt else { return }
        elapsedSeconds = max(0, Int(now().timeIntervalSince(startedAt)))
        isRunning = false
        isPaused = true
        self.startedAt = nil
        speaker.endAnnouncements()
    }

    /// Resumes a paused timer from its preserved elapsed time: the
    /// clock restarts from the frozen elapsed value and the
    /// announcement schedule continues where it left off (the next
    /// announcement is due at its original elapsed time, not a
    /// fresh interval after the resume). No-op unless paused.
    func resume() {
        guard isPaused else { return }
        startedAt = now().addingTimeInterval(-TimeInterval(elapsedSeconds))
        isPaused = false
        isRunning = true
        speaker.beginAnnouncements()
    }

    /// Advances the timer to the injected clock's now. Speaks at
    /// most one announcement per tick: if several announcements came
    /// due since the last tick (e.g. ticks were throttled in the
    /// background), they collapse into a single "Charge monitor"
    /// rather than repeating back to back. Every cue — normal,
    /// collapsed catch-up, or after a resume — is preceded by the
    /// beep-beep alert: the beeps play first and the spoken phrase
    /// starts when they finish. The beep's completion always fires
    /// (see `ArrestSpeaker.playAlertBeeps`), so the spoken cue is
    /// never blocked by a beep problem.
    func tick() {
        guard isRunning, let startedAt else { return }
        elapsedSeconds = max(0, Int(now().timeIntervalSince(startedAt)))
        let dueCount = ArrestAnnouncementSchedule.announcementTimes(upTo: elapsedSeconds).count
        if dueCount > announcedCount {
            announcedCount = dueCount
            speaker.playAlertBeeps { [speaker] in
                speaker.speak(
                    ArrestAnnouncementSchedule.announcementText,
                    volume: ArrestAnnouncementSchedule.announcementVolume
                )
            }
        }
    }
}

/// The real announcer: AVSpeechSynthesizer over an AVAudioSession
/// configured for playback with ducking, so announcements play
/// through the device speaker even with the mute switch on and duck
/// other audio instead of stopping it. The project declares the
/// Audio background mode (UIBackgroundModes), and the session stays
/// active from `beginAnnouncements()` to `endAnnouncements()`, so
/// announcements continue with the screen locked.
///
/// Each cue is preceded by the beep-beep alert (Kyle, 2026-12-03):
/// the bundled `beep-beep.mp3` clip plays through the same playback
/// session via AVAudioPlayer, and the spoken utterance starts when
/// the player reports it finished. The beep is fail-safe — a
/// missing clip, a player that cannot be created, a decode error,
/// or a refused play() all call the cue's completion immediately,
/// so the spoken announcement is never delayed or blocked.
///
/// This is the single point where cue utterances are created, and
/// each one is pinned to the requested volume — for announcements
/// that is `ArrestAnnouncementSchedule.announcementVolume` (1.0,
/// the AVSpeechUtterance maximum), so no cue can go out quieter.
/// The beep player is likewise pinned to volume 1.0. Utterance
/// volume is relative to the iPhone's hardware volume, which an
/// app cannot override: 1.0 is the loudest the API allows.
final class SpeechAnnouncer: NSObject, ArrestSpeaker {

    private let synthesizer = AVSpeechSynthesizer()
    private var beepPlayer: AVAudioPlayer?
    private var pendingBeepCompletion: (() -> Void)?

    func beginAnnouncements() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.duckOthers])
        try? session.setActive(true)
    }

    func playAlertBeeps(completion: @escaping () -> Void) {
        guard let url = Bundle.main.url(forResource: "beep-beep", withExtension: "mp3"),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            // Fail-safe: no clip, no beeps — the spoken cue
            // still fires on time.
            completion()
            return
        }
        beepPlayer = player
        pendingBeepCompletion = completion
        player.delegate = self
        player.volume = 1.0
        if !player.play() {
            finishBeeps()
        }
    }

    func speak(_ text: String, volume: Float) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.volume = volume
        synthesizer.speak(utterance)
    }

    func endAnnouncements() {
        // Drop any pending beep completion first, so a cue whose
        // beeps are still playing when announcements end is never
        // spoken after the fact.
        pendingBeepCompletion = nil
        beepPlayer?.stop()
        beepPlayer = nil
        synthesizer.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    /// Fires the pending cue completion exactly once and releases
    /// the beep player. Called when the beeps finish, when they
    /// fail, and when play() refuses to start.
    private func finishBeeps() {
        let completion = pendingBeepCompletion
        pendingBeepCompletion = nil
        beepPlayer = nil
        completion?()
    }
}

extension SpeechAnnouncer: AVAudioPlayerDelegate {

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // Ignore stale callbacks from a player that is no longer
        // the current beep player (e.g. one stopped by
        // `endAnnouncements`, whose completion was already dropped).
        guard player === beepPlayer else { return }
        finishBeeps()
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        guard player === beepPlayer else { return }
        finishBeeps()
    }
}
