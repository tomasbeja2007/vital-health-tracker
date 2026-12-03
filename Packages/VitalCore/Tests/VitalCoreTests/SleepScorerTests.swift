import XCTest
@testable import VitalCore

final class SleepScorerTests: XCTestCase {
    let calendar = TestCalendars.newYork
    let wakeDay = makeDate(2026, 3, 10)
    let bed = makeDate(2026, 3, 9, 23)

    func testZeroInBedReturnsNil() {
        let empty = NightSleep(wakeDay: wakeDay, sourceID: "watch", sourceName: "Apple Watch", bedtime: bed, wakeTime: bed, segments: [])
        XCTAssertNil(SleepScorer.score(night: empty, needMinutes: 480, recentNights: [], calendar: calendar))
        let instant = makeNight(wakeDay: wakeDay, bed: bed, parts: [Part(0, .asleepUnspecified)])
        XCTAssertNil(SleepScorer.score(night: instant, needMinutes: 480, recentNights: [], calendar: calendar))
    }

    func testNoStagesDropsRestorativeAndReweights() throws {
        // 6 h asleep in 8 h in bed, no stages, no history for consistency.
        let night = makeNight(wakeDay: wakeDay, bed: bed, parts: [Part(360, .asleepUnspecified), Part(120, .inBed)])
        let result = try XCTUnwrap(SleepScorer.score(night: night, needMinutes: 480, recentNights: [], calendar: calendar))
        XCTAssertFalse(result.stagesAvailable)
        XCTAssertNil(result.restorativeScore)
        XCTAssertNil(result.consistencyScore)
        XCTAssertEqual(result.durationScore, 75)
        XCTAssertEqual(result.efficiencyScore, 33)
        XCTAssertEqual(result.interruptionScore, 100)
        // (75·40 + 33.3·20 + 100·10) / 70 = 66.7
        XCTAssertEqual(result.score, 67)
        XCTAssertEqual(result.band, .thriving, "67 is the first Thriving score")
        XCTAssertEqual(result.debtMinutes, 120, accuracy: 0.001)
    }

    func testStagedNightUsesRestorativeShare() throws {
        // 8 h asleep, deep 48 + REM 48 = 20 % restorative → half of the 40 % target.
        let night = makeNight(wakeDay: wakeDay, bed: bed, parts: [Part(48, .deep), Part(48, .rem), Part(384, .core)])
        let result = try XCTUnwrap(SleepScorer.score(night: night, needMinutes: 480, recentNights: [], calendar: calendar))
        XCTAssertTrue(result.stagesAvailable)
        XCTAssertEqual(result.restorativeScore, 50)
        // (100·40 + 100·20 + 100·10 + 50·15) / 85 = 91.2
        XCTAssertEqual(result.score, 91)
        XCTAssertEqual(result.band, .thriving)
    }

    func testIdenticalWeekIsFullyConsistent() throws {
        let nights = consecutiveDays(7, endingOn: wakeDay).map { simpleNight(wakeDay: $0, bedMinutes: -60) }
        let tonight = try XCTUnwrap(nights.last)
        let result = try XCTUnwrap(SleepScorer.score(night: tonight, needMinutes: 480, recentNights: Array(nights.dropLast()), calendar: calendar))
        XCTAssertEqual(result.consistencyScore, 100)
        XCTAssertEqual(result.consistencyPercent, 100)
        XCTAssertEqual(result.score, 100)
    }

    func testInterruptionsLowerTheScore() throws {
        let night = makeNight(wakeDay: wakeDay, bed: bed, parts: [Part(200, .asleepUnspecified), Part(20, .awake), Part(200, .asleepUnspecified),
                                                                Part(10, .awake), Part(50, .asleepUnspecified)])
        let result = try XCTUnwrap(SleepScorer.score(night: night, needMinutes: 480, recentNights: [], calendar: calendar))
        XCTAssertEqual(night.interruptions, 2)
        XCTAssertEqual(result.interruptionScore, 70)
    }

    func testSleepNeed() {
        let nights = consecutiveDays(3, endingOn: wakeDay).map { simpleNight(wakeDay: $0, bedMinutes: -60, wakeMinutes: 360) } // 7 h each
        XCTAssertEqual(SleepNeed.minutes(override: nil, previousDayEffort: nil, recentNights: []), 480)
        XCTAssertEqual(SleepNeed.minutes(override: nil, previousDayEffort: 69, recentNights: []), 480)
        XCTAssertEqual(SleepNeed.minutes(override: nil, previousDayEffort: 70, recentNights: []), 510)
        XCTAssertEqual(SleepNeed.minutes(override: nil, previousDayEffort: nil, recentNights: nights), 540)   // 180 min short → +60 (cap)
        XCTAssertEqual(SleepNeed.minutes(override: nil, previousDayEffort: nil, recentNights: [nights[2]]), 500) // 60 short → +20 (nights[0] spans the DST jump, so it is 6 h)
        XCTAssertEqual(SleepNeed.minutes(override: 540, previousDayEffort: nil, recentNights: []), 540)
        XCTAssertEqual(SleepNeed.minutes(override: 540, previousDayEffort: 80, recentNights: nights), 540 + 30 + 60)
    }
}
