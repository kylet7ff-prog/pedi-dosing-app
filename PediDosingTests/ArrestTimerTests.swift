//
//  ArrestTimerTests.swift
//  PediDosingTests
//
//  Arrest timer cases (Kyle amendment, 2026-12-03): the "Charge
//  monitor" announcement schedule — first at 1:45 elapsed (105 s),
//  then every 2 minutes (225 s, 345 s, …), 15 seconds before each
//  2-minute rhythm check — driven entirely by a fake speaker and a
//  fake clock, so no real audio and no real waiting. All data is
//  synthetic; the announcement text is Kyle's exact wording.
//

import XCTest
@testable import PediDosing

@MainActor
final class ArrestTimerTests: XCTestCase {

    /// An ArrestSpeaker that records what it was asked to say.
    private final class FakeSpeaker: ArrestSpeaker {
        private(set) var spokenTexts: [String] = []
        private(set) var beginCount = 0
        private(set) var endCount = 0

        func beginAnnouncements() { beginCount += 1 }
        func speak(_ text: String) { spokenTexts.append(text) }
        func endAnnouncements() { endCount += 1 }
    }

    /// A manually advanced clock for the timer's `now`.
    private final class FakeClock {
        var now = Date(timeIntervalSince1970: 1_000_000)
        func advance(by seconds: TimeInterval) {
            now = now.addingTimeInterval(seconds)
        }
    }

    private func makeTimer() -> (timer: ArrestTimer, speaker: FakeSpeaker, clock: FakeClock) {
        let speaker = FakeSpeaker()
        let clock = FakeClock()
        let timer = ArrestTimer(speaker: speaker, now: { clock.now })
        return (timer, speaker, clock)
    }

    // MARK: - Schedule

    func testScheduleHasNoAnnouncementBefore105Seconds() {
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTimes(upTo: 0), [])
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTimes(upTo: 104), [])
    }

    func testScheduleFirstAnnouncementAt105Seconds() {
        XCTAssertEqual(ArrestAnnouncementSchedule.firstAnnouncementSeconds, 105)
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTimes(upTo: 105), [105])
    }

    func testScheduleRepeatsEvery120SecondsAfterFirst() {
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementIntervalSeconds, 120)
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTime(index: 0), 105)
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTime(index: 1), 225)
        XCTAssertEqual(ArrestAnnouncementSchedule.announcementTime(index: 2), 345)
        XCTAssertEqual(
            ArrestAnnouncementSchedule.announcementTimes(upTo: 465),
            [105, 225, 345, 465]
        )
    }

    // MARK: - Timer behavior

    func testTimerSpeaksNothingBefore105Seconds() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 104)
        timer.tick()
        XCTAssertEqual(timer.elapsedSeconds, 104)
        XCTAssertEqual(speaker.spokenTexts, [])
    }

    func testTimerSpeaksChargeMonitorAt105Seconds() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 105)
        timer.tick()
        XCTAssertEqual(speaker.spokenTexts, ["Charge monitor"])
    }

    func testTimerSpeaksAgainAt225Seconds() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 105)
        timer.tick()
        clock.advance(by: 120)
        timer.tick()
        XCTAssertEqual(speaker.spokenTexts, ["Charge monitor", "Charge monitor"])
    }

    func testTimerDoesNotRepeatAnAnnouncementOnLaterTicks() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 105)
        timer.tick()
        clock.advance(by: 30)
        timer.tick()
        timer.tick()
        XCTAssertEqual(speaker.spokenTexts, ["Charge monitor"])
    }

    func testStopFreezesElapsedAndEndsAnnouncements() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 130)
        timer.tick()
        timer.stop()

        XCTAssertFalse(timer.isRunning)
        XCTAssertEqual(timer.elapsedSeconds, 130)
        XCTAssertEqual(speaker.endCount, 1)

        // Time passing after the stop changes nothing: the display
        // stays frozen and no further announcements are spoken.
        clock.advance(by: 600)
        timer.tick()
        XCTAssertEqual(timer.elapsedSeconds, 130)
        XCTAssertEqual(speaker.spokenTexts, ["Charge monitor"])
    }

    func testStartAfterStopResetsElapsedAndSchedule() {
        let (timer, speaker, clock) = makeTimer()
        timer.start()
        clock.advance(by: 130)
        timer.tick()
        timer.stop()

        timer.start()
        XCTAssertTrue(timer.isRunning)
        XCTAssertEqual(timer.elapsedSeconds, 0)
        XCTAssertEqual(speaker.beginCount, 2)

        clock.advance(by: 105)
        timer.tick()
        XCTAssertEqual(speaker.spokenTexts, ["Charge monitor", "Charge monitor"])
    }

    func testElapsedTextFormatsMinutesAndSeconds() {
        let (timer, _, clock) = makeTimer()
        XCTAssertEqual(timer.elapsedText, "0:00")
        timer.start()
        clock.advance(by: 105)
        timer.tick()
        XCTAssertEqual(timer.elapsedText, "1:45")
    }
}
