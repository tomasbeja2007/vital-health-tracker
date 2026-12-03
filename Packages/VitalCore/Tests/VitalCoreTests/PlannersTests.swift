import XCTest
@testable import VitalCore

final class BedtimeTests: XCTestCase {
    let calendar = TestCalendars.newYork

    func testBedtimeCrossesMidnight() throws {
        let nights = consecutiveDays(7, endingOn: makeDate(2026, 3, 10)).map { simpleNight(wakeDay: $0, bedMinutes: -90, wakeMinutes: 360) }
        let suggestion = try XCTUnwrap(BedtimePlanner.suggest(recentNights: nights, needMinutes: 480, calendar: calendar))
        XCTAssertEqual(suggestion.usualWakeMinutes, 360)
        XCTAssertEqual(suggestion.bedtimeMinutes, 1305)   // 06:00 − 8 h − 15 min = 21:45 the evening before
        XCTAssertEqual(VitalFormat.clock(minutesSinceMidnight: suggestion.bedtimeMinutes), "21:45")
        XCTAssertEqual(suggestion.needMinutes, 480)
    }

    func testDemoBedtime() throws {
        let nights = consecutiveDays(5, endingOn: makeDate(2026, 3, 10)).map { simpleNight(wakeDay: $0, bedMinutes: -60, wakeMinutes: 420) }
        let suggestion = try XCTUnwrap(BedtimePlanner.suggest(recentNights: nights, needMinutes: 485, calendar: calendar))
        XCTAssertEqual(VitalFormat.clock(minutesSinceMidnight: suggestion.bedtimeMinutes), "22:40")
    }

    func testLateRiserGetsAfterMidnightBedtime() throws {
        let nights = consecutiveDays(5, endingOn: makeDate(2026, 3, 10)).map { simpleNight(wakeDay: $0, bedMinutes: 90, wakeMinutes: 600) }
        let suggestion = try XCTUnwrap(BedtimePlanner.suggest(recentNights: nights, needMinutes: 480, calendar: calendar))
        XCTAssertEqual(suggestion.bedtimeMinutes, 105)
    }

    func testNeedsThreeNights() {
        let nights = consecutiveDays(2, endingOn: makeDate(2026, 3, 10)).map { simpleNight(wakeDay: $0, bedMinutes: -60) }
        XCTAssertNil(BedtimePlanner.suggest(recentNights: nights, needMinutes: 480, calendar: calendar))
    }
}

final class HealthMonitorTests: XCTestCase {
    let calendar = TestCalendars.newYork
    let today = makeDate(2026, 3, 10)

    /// 30 earlier days of steady vitals (no respiratory rate or blood oxygen at all).
    func history() -> [DaySummary] {
        consecutiveDays(30, endingOn: DayMath.adding(days: -1, to: today, calendar: calendar)).enumerated().map { index, day in
            DaySummary(day: day, restingHeartRate: index.isMultiple(of: 2) ? 54 : 56,
                       hrv: SourcedValue(value: index.isMultiple(of: 2) ? 50 : 52, sourceID: "watch", sourceName: "Apple Watch"),
                       wristTemperature: index.isMultiple(of: 2) ? 35.0 : 35.2)
        }
    }

    func todayValues(rhr: Double = 55, hrv: Double = 51, temp: Double = 35.1) -> DaySummary {
        DaySummary(day: today, restingHeartRate: rhr, hrv: SourcedValue(value: hrv, sourceID: "watch", sourceName: "Apple Watch"),
                   wristTemperature: temp)
    }

    func testPartialMetricsShrinkTheDenominator() {
        let result = HealthMonitor.evaluate(day: today, days: history() + [todayValues()], calendar: calendar)
        XCTAssertEqual(result.total, 3)
        XCTAssertEqual(result.withinCount, 3)
        XCTAssertEqual(result.unavailable, [.respiratoryRate, .bloodOxygen])
        XCTAssertEqual(result.items.map { $0.metric }, [.hrv, .restingHeartRate, .wristTemperature])
        XCTAssertFalse(result.showsDoctorNote)
    }

    func testOutsideRange() throws {
        let result = HealthMonitor.evaluate(day: today, days: history() + [todayValues(rhr: 62)], calendar: calendar)
        XCTAssertEqual(result.withinCount, 2)
        let rhr = try XCTUnwrap(result.items.first { $0.metric == .restingHeartRate })
        XCTAssertFalse(rhr.isWithin)
        XCTAssertEqual(rhr.consecutiveOutsideDays, 1)
        XCTAssertFalse(result.showsDoctorNote)
    }

    func testTemperatureUsesHalfDegreeTolerance() {
        let warm = HealthMonitor.evaluate(day: today, days: history() + [todayValues(temp: 35.55)], calendar: calendar)
        XCTAssertEqual(warm.items.first { $0.metric == .wristTemperature }?.isWithin, true)
        let hot = HealthMonitor.evaluate(day: today, days: history() + [todayValues(temp: 35.7)], calendar: calendar)
        XCTAssertEqual(hot.items.first { $0.metric == .wristTemperature }?.isWithin, false)
    }

    func testDoctorNoteAfterThreeDaysOutside() {
        var days = history()
        days[days.count - 1].restingHeartRate = 65
        days[days.count - 2].restingHeartRate = 65
        let three = HealthMonitor.evaluate(day: today, days: days + [todayValues(rhr: 65)], calendar: calendar)
        XCTAssertEqual(three.items.first { $0.metric == .restingHeartRate }?.consecutiveOutsideDays, 3)
        XCTAssertTrue(three.showsDoctorNote)

        var twoDays = history()
        twoDays[twoDays.count - 1].restingHeartRate = 65
        let two = HealthMonitor.evaluate(day: today, days: twoDays + [todayValues(rhr: 65)], calendar: calendar)
        XCTAssertEqual(two.items.first { $0.metric == .restingHeartRate }?.consecutiveOutsideDays, 2)
        XCTAssertFalse(two.showsDoctorNote)
    }

    func testNothingAvailable() {
        let result = HealthMonitor.evaluate(day: today, days: [], calendar: calendar)
        XCTAssertEqual(result.total, 0)
        XCTAssertEqual(result.withinCount, 0)
        XCTAssertEqual(result.unavailable, MetricKind.monitored)
        XCTAssertFalse(result.showsDoctorNote)
    }
}

final class StressAndVitalityTests: XCTestCase {
    let calendar = TestCalendars.newYork

    func testStressBucketsHourly() throws {
        let samples = [
            HeartSample(date: makeDate(2026, 3, 10, 3), bpm: 50),          // night: ignored
            HeartSample(date: makeDate(2026, 3, 10, 9, 5), bpm: 64),
            HeartSample(date: makeDate(2026, 3, 10, 9, 40), bpm: 66),
            HeartSample(date: makeDate(2026, 3, 10, 14, 10), bpm: 90),
            HeartSample(date: makeDate(2026, 3, 10, 18, 30), bpm: 150),    // inside the workout: ignored
            HeartSample(date: makeDate(2026, 3, 10, 20, 15), bpm: 100),
        ]
        let workout = WorkoutSummary(id: "run", kind: .run, start: makeDate(2026, 3, 10, 18), end: makeDate(2026, 3, 10, 18, 45))
        let result = try XCTUnwrap(StressScorer.evaluate(heartSamples: samples, restingHR: 60, workouts: [workout], calendar: calendar))
        XCTAssertEqual(result.readings.map { $0.level }, [.calm, .elevated, .high])
        XCTAssertEqual(result.readings.first?.hourStart, makeDate(2026, 3, 10, 9))
        XCTAssertEqual(result.current, .high)
        XCTAssertEqual(result.lastReading, makeDate(2026, 3, 10, 20, 15))
    }

    func testStressHiddenWithoutDaytimeHeartRate() {
        XCTAssertNil(StressScorer.evaluate(heartSamples: [HeartSample(date: makeDate(2026, 3, 10, 2), bpm: 55)], restingHR: 55,
                                           workouts: [], calendar: calendar))
        XCTAssertNil(StressScorer.evaluate(heartSamples: [], restingHR: nil, workouts: [], calendar: calendar))
    }

    func testVitalityReweightsMissingParts() {
        XCTAssertNil(VitalityScorer.score(sleepScores: [], recoveryScores: [], dailySteps: [], vo2Max: nil, age: nil))
        XCTAssertEqual(VitalityScorer.score(sleepScores: [80], recoveryScores: [], dailySteps: [], vo2Max: nil, age: nil), 80)
        // (0.3·80 + 0.3·70 + 0.2·50) / 0.8 = 68.75
        XCTAssertEqual(VitalityScorer.score(sleepScores: [80], recoveryScores: [70], dailySteps: [4000], vo2Max: nil, age: nil), 69)
        XCTAssertEqual(VitalityScorer.score(sleepScores: [], recoveryScores: [], dailySteps: [20000], vo2Max: nil, age: nil), 100)
        let withVO2 = VitalityScorer.score(sleepScores: [80], recoveryScores: [70], dailySteps: [8000], vo2Max: 46.2, age: 35)
        XCTAssertNotNil(withVO2)
        XCTAssertTrue((0...100).contains(withVO2 ?? -1))
    }
}
