import XCTest
@testable import VitalCore

final class MilestoneTests: XCTestCase {
    let calendar = TestCalendars.newYork
    let end = makeDate(2026, 3, 10)

    /// Consecutive nights ending on `end`, bedtime 23:00 plus each offset (minutes).
    func bedtimeNights(_ offsets: [Int]) -> [NightSleep] {
        let days = consecutiveDays(offsets.count, endingOn: end)
        return zip(days, offsets).map { simpleNight(wakeDay: $0, bedMinutes: -60 + $1) }
    }

    func evaluate(nights: [NightSleep] = [], days: [DaySummary] = [], recovery: [Date: Int] = [:],
                  unlocked: Set<MilestoneKind> = []) -> [MilestoneKind: Date] {
        MilestoneEvaluator.evaluate(nights: nights, days: days, recoveryScores: recovery, alreadyUnlocked: unlocked, calendar: calendar)
    }

    func testFirstNight() {
        XCTAssertNil(evaluate()[.firstNight])
        let nights = bedtimeNights([0, 0])
        XCTAssertEqual(evaluate(nights: nights)[.firstNight], consecutiveDays(2, endingOn: end)[0])
    }

    func testSevenConsistentBedtimesExactThreshold() {
        XCTAssertNil(evaluate(nights: bedtimeNights([0, 10, -5, 5, 0, 10]))[.sevenBedtimes], "six is not enough")
        XCTAssertEqual(evaluate(nights: bedtimeNights([0, 10, -5, 5, 0, 10, 5]))[.sevenBedtimes], end)
        XCTAssertNil(evaluate(nights: bedtimeNights([0, 10, -5, 45, 0, 10, 5]))[.sevenBedtimes], "a 45-minute outlier breaks the run")
        XCTAssertEqual(MilestoneEvaluator.consistentBedtimeStreak(nights: bedtimeNights([0, 10, -5, 45, 40, 50]), calendar: calendar), 3)

        // A missing night breaks consecutiveness.
        var gap = bedtimeNights([0, 0, 0, 0, 0, 0, 0, 0])
        gap.remove(at: 3)
        XCTAssertNil(evaluate(nights: gap)[.sevenBedtimes])
    }

    func testNoDoubleUnlock() {
        let nights = bedtimeNights(Array(repeating: 0, count: 8))
        let first = evaluate(nights: nights)
        XCTAssertNotNil(first[.firstNight])
        XCTAssertNotNil(first[.sevenBedtimes])
        let second = evaluate(nights: nights, unlocked: Set(first.keys))
        XCTAssertTrue(second.isEmpty)
    }

    func testThirtyDaysOfData() {
        let thirty = consecutiveDays(30, endingOn: end).map { DaySummary(day: $0, steps: 5000) }
        XCTAssertNil(evaluate(days: Array(thirty.dropLast()))[.thirtyDays])
        XCTAssertEqual(evaluate(days: thirty)[.thirtyDays], end)
    }

    func testHundredThousandStepsInAWeek() {
        let week = consecutiveDays(7, endingOn: end)
        let exact = week.enumerated().map { DaySummary(day: $1, steps: $0 == 6 ? 14_284 : 14_286) }       // 100,000
        let short = week.enumerated().map { DaySummary(day: $1, steps: $0 == 6 ? 14_283 : 14_286) }       // 99,999
        XCTAssertEqual(evaluate(days: exact)[.hundredKSteps], end)
        XCTAssertNil(evaluate(days: short)[.hundredKSteps])
        let progress = MilestoneEvaluator.progress(.hundredKSteps, nights: [], days: short, recoveryScores: [:], calendar: calendar)
        XCTAssertEqual(progress.best ?? 0, 99_999, accuracy: 0.001)
        XCTAssertLessThan(progress.fraction, 1)
        XCTAssertEqual(progress.target, 100_000)
    }

    func testThrivingWeek() {
        let week = consecutiveDays(7, endingOn: end)
        func scores(_ value: Int, count: Int = 7) -> [Date: Int] {
            Dictionary(uniqueKeysWithValues: week.suffix(count).map { ($0, value) })
        }
        // Seven days at exactly 67: the first window with five scored days already qualifies.
        XCTAssertEqual(evaluate(recovery: scores(67))[.thrivingWeek], week[4])
        XCTAssertNil(evaluate(recovery: scores(66))[.thrivingWeek])
        XCTAssertNil(evaluate(recovery: scores(90, count: 4))[.thrivingWeek], "needs at least five scored days")
        XCTAssertEqual(evaluate(recovery: scores(90, count: 5))[.thrivingWeek], end)
    }

    func testNewHRVHigh() {
        let days = consecutiveDays(31, endingOn: end)
        func summaries(last: Double, source: String = "watch", historySource: String = "watch", historyCount: Int = 30) -> [DaySummary] {
            let history = days.dropLast().suffix(historyCount).map {
                DaySummary(day: $0, hrv: SourcedValue(value: 50, sourceID: historySource, sourceName: historySource))
            }
            return history + [DaySummary(day: end, hrv: SourcedValue(value: last, sourceID: source, sourceName: source))]
        }
        XCTAssertEqual(evaluate(days: summaries(last: 51))[.hrvHigh], end)
        XCTAssertNil(evaluate(days: summaries(last: 50))[.hrvHigh], "equal is not a new high")
        XCTAssertNil(evaluate(days: summaries(last: 60, historyCount: 29))[.hrvHigh], "needs 30 earlier values")
        XCTAssertNil(evaluate(days: summaries(last: 60, historySource: "oura"))[.hrvHigh], "other sources don't count")
    }

    func testProgressFractions() {
        let progress = MilestoneEvaluator.progress(.sevenBedtimes, nights: bedtimeNights([0, 5, 10]), days: [], recoveryScores: [:], calendar: calendar)
        XCTAssertEqual(progress.fraction, 3.0 / 7.0, accuracy: 1e-9)
        XCTAssertEqual(progress.best, 3)
        XCTAssertEqual(progress.target, 7)
        let done = MilestoneEvaluator.progress(.firstNight, nights: bedtimeNights([0]), days: [], recoveryScores: [:], calendar: calendar)
        XCTAssertEqual(done.fraction, 1)
        let empty = MilestoneEvaluator.progress(.hrvHigh, nights: [], days: [], recoveryScores: [:], calendar: calendar)
        XCTAssertEqual(empty.fraction, 0)
        XCTAssertNil(empty.best)
    }
}
