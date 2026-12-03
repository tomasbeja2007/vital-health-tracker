import XCTest
@testable import VitalCore

final class DemoDataTests: XCTestCase {
    let calendar = TestCalendars.newYork
    let end = makeDate(2026, 3, 10)

    func testSameSeedSameData() {
        let a = DemoDataGenerator(seed: 42, endDay: end, calendar: calendar)
        let b = DemoDataGenerator(seed: 42, endDay: makeDate(2026, 3, 10, 17), calendar: calendar)
        let other = DemoDataGenerator(seed: 7, endDay: end, calendar: calendar)
        var differences = 0
        for offset in stride(from: 0, to: 400, by: 37) {
            let day = DayMath.adding(days: -offset, to: end, calendar: calendar)
            XCTAssertEqual(a.summary(for: day), b.summary(for: day))
            XCTAssertEqual(a.sleepSamples(forWakeDay: day), b.sleepSamples(forWakeDay: day))
            XCTAssertEqual(a.heartSamples(for: day), b.heartSamples(for: day))
            XCTAssertEqual(a.workouts(for: day), b.workouts(for: day))
            if a.summary(for: day) != other.summary(for: day) { differences += 1 }
        }
        XCTAssertGreaterThan(differences, 0, "a different seed gives different data")
        XCTAssertEqual(a.personName, "Jordan")
        XCTAssertEqual(a.days.count, 400)
        XCTAssertNil(a.summary(for: DayMath.adding(days: 1, to: end, calendar: calendar)))
        XCTAssertNil(a.summary(for: DayMath.adding(days: -400, to: end, calendar: calendar)))
        XCTAssertTrue(a.sleepSamples(forWakeDay: DayMath.adding(days: 1, to: end, calendar: calendar)).isEmpty)
    }

    func testEveryDayIsPhysiologicallyPlausible() throws {
        let generator = DemoDataGenerator(seed: 42, endDay: end, calendar: calendar)
        var workoutCount = 0
        for day in generator.days {
            let summary = try XCTUnwrap(generator.summary(for: day))
            XCTAssertTrue((40...90).contains(summary.restingHeartRate ?? -1), "rhr \(day)")
            XCTAssertTrue((15...150).contains(summary.hrv?.value ?? -1), "hrv \(day)")
            XCTAssertTrue((10...22).contains(summary.respiratoryRate ?? -1))
            XCTAssertTrue((90...100).contains(summary.bloodOxygen ?? -1))
            XCTAssertTrue((33...38).contains(summary.wristTemperature ?? -1))
            XCTAssertTrue((500...40_000).contains(summary.steps ?? -1))
            XCTAssertTrue((100...3_000).contains(summary.activeEnergy ?? -1))
            XCTAssertTrue((60...200).contains(summary.maxHeartRate ?? -1))
            if let vo2 = summary.vo2Max { XCTAssertTrue((30...60).contains(vo2)) }
            if let weight = summary.weight { XCTAssertTrue((60...90).contains(weight)) }

            let heart = generator.heartSamples(for: day)
            XCTAssertFalse(heart.isEmpty)
            XCTAssertTrue(heart.allSatisfy { (35...200).contains($0.bpm) })
            XCTAssertTrue(heart.allSatisfy { calendar.isDate($0.date, inSameDayAs: day) })

            let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: day, samples: generator.sleepSamples(forWakeDay: day),
                                                           preferredSourceID: nil, calendar: calendar), "night \(day)")
            XCTAssertEqual(night.sourceName, "Apple Watch")
            XCTAssertTrue(night.hasStages)
            XCTAssertTrue((180...720).contains(night.inBedMinutes), "in bed \(night.inBedMinutes)")
            XCTAssertLessThanOrEqual(night.asleepMinutes, night.inBedMinutes)
            XCTAssertGreaterThan(night.efficiency, 0.6)
            let share = night.restorativeMinutes / night.asleepMinutes
            XCTAssertTrue((0.2...0.6).contains(share), "restorative \(share)")

            let workouts = generator.workouts(for: day)
            workoutCount += workouts.count
            for workout in workouts {
                XCTAssertGreaterThan(workout.end, workout.start)
                XCTAssertGreaterThanOrEqual(workout.start, night.wakeTime, "workouts start after waking")
                XCTAssertTrue((70...190).contains(workout.averageHeartRate ?? -1))
            }
        }
        let perWeek = Double(workoutCount) / (400.0 / 7.0)
        XCTAssertTrue((2.8...4.6).contains(perWeek), "workouts per week \(perWeek)")
    }

    func testStoryBeats() {
        let generator = DemoDataGenerator(seed: 42, endDay: end, calendar: calendar)
        func values(_ offsets: ClosedRange<Int>, _ read: (DaySummary) -> Double?) -> Double {
            let list = offsets.compactMap { generator.summary(for: DayMath.adding(days: -$0, to: end, calendar: calendar)) }.compactMap(read)
            return Stats.mean(list) ?? .nan
        }
        // Sick week: offsets 43…45 are its worst days.
        XCTAssertLessThan(values(43...45) { $0.hrv?.value } + 8, values(53...60) { $0.hrv?.value })
        XCTAssertGreaterThan(values(43...45) { $0.restingHeartRate }, values(53...60) { $0.restingHeartRate } + 3)
        // Improving trend over the 400 days.
        XCTAssertGreaterThan(values(0...59) { $0.hrv?.value }, values(340...399) { $0.hrv?.value } + 3)
        XCTAssertLessThan(values(0...59) { $0.restingHeartRate } + 2, values(340...399) { $0.restingHeartRate })
        // Holiday (offsets 120…129) has late bedtimes.
        func bedtime(_ offsets: ClosedRange<Int>) -> Double {
            let minutes = offsets.compactMap { offset -> Double? in
                let day = DayMath.adding(days: -offset, to: end, calendar: calendar)
                guard let night = SleepAssembler.night(forWakeDay: day, samples: generator.sleepSamples(forWakeDay: day),
                                                       preferredSourceID: nil, calendar: calendar) else { return nil }
                return DayMath.minutesSinceNoon(night.bedtime, calendar: calendar)
            }
            return Stats.mean(minutes) ?? .nan
        }
        XCTAssertGreaterThan(bedtime(120...129), bedtime(151...160) + 45)
    }
}

final class EngineTests: XCTestCase {
    let calendar = TestCalendars.newYork
    let end = makeDate(2026, 3, 10)

    struct Fixture {
        var summaries: [DaySummary]
        var nights: [NightSleep]
    }

    func fixture(_ generator: DemoDataGenerator, days count: Int = 120) -> Fixture {
        let days = consecutiveDays(count, endingOn: end)
        let samples = days.flatMap { generator.sleepSamples(forWakeDay: $0) }
        return Fixture(summaries: days.compactMap { generator.summary(for: $0) },
                       nights: SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: calendar))
    }

    func testFullDemoDay() throws {
        let generator = DemoDataGenerator(endDay: end, calendar: calendar)
        let data = fixture(generator)
        let input = EngineInput(day: end, days: data.summaries, nights: data.nights, heartSamples: generator.heartSamples(for: end),
                                workouts: generator.workouts(for: end), previousDayEffort: 40, recentRecovery: [:],
                                profile: generator.profile, now: makeDate(2026, 3, 10, 8, 12))
        let report = DailyEngine.report(input, calendar: calendar)
        XCTAssertEqual(report.calibration, .established)
        XCTAssertFalse(report.nightPending)
        let sleep = try XCTUnwrap(report.sleep)
        let recovery = try XCTUnwrap(report.recovery)
        XCTAssertTrue((0...100).contains(sleep.score))
        XCTAssertTrue((0...100).contains(recovery.score))
        XCTAssertTrue((0...100).contains(report.effort.score))
        XCTAssertFalse(report.effort.estimatedFromMovement)
        XCTAssertEqual(report.suggestedEffort, EffortScorer.suggestedRange(for: recovery.band))
        XCTAssertEqual(report.healthMonitor.total, 5)
        XCTAssertNotNil(report.bedtime)
        XCTAssertNotNil(report.stress)
        XCTAssertEqual(report.timeOfDay, .dawn)
        XCTAssertEqual(report.scores, DailyScores(day: end, sleep: sleep.score, recovery: recovery.score, effort: report.effort.score))
        XCTAssertFalse(report.headline.headline.contains("{"))
        XCTAssertFalse(report.headline.body.contains("{"))
        XCTAssertEqual(DailyEngine.report(input, calendar: calendar), report, "pure and deterministic")
    }

    func testCalibratingWithTwoNights() {
        let generator = DemoDataGenerator(endDay: end, calendar: calendar)
        let data = fixture(generator, days: 40)
        let input = EngineInput(day: end, days: data.summaries, nights: Array(data.nights.suffix(2)), profile: generator.profile,
                                now: makeDate(2026, 3, 10, 9))
        let report = DailyEngine.report(input, calendar: calendar)
        XCTAssertEqual(report.calibration, .calibrating(remaining: 2))
        XCTAssertNil(report.sleep)
        XCTAssertNil(report.recovery)
        XCTAssertNil(report.suggestedEffort)
        XCTAssertTrue(report.headline.id.hasPrefix("calibrating"), report.headline.id)
        XCTAssertEqual(report.insightContext.nightsRemaining, 2)
    }

    func testNightPendingAndMovementFallback() {
        let generator = DemoDataGenerator(endDay: end, calendar: calendar)
        let data = fixture(generator, days: 40)
        let earlier = data.nights.filter { $0.wakeDay < end }
        let input = EngineInput(day: end, days: data.summaries, nights: earlier, heartSamples: [], workouts: [],
                                profile: generator.profile, now: makeDate(2026, 3, 10, 7, 30))
        let report = DailyEngine.report(input, calendar: calendar)
        XCTAssertTrue(report.nightPending)
        XCTAssertNil(report.night)
        XCTAssertNil(report.sleep)
        XCTAssertTrue(report.headline.id.hasPrefix("pending"), report.headline.id)
        XCTAssertTrue(report.effort.estimatedFromMovement)
        XCTAssertNotNil(report.scores.effort)
        XCTAssertNil(report.stress, "no daytime heart rate, no stress tile")

        let later = EngineInput(day: end, days: data.summaries, nights: earlier, profile: generator.profile, now: makeDate(2026, 3, 10, 15))
        XCTAssertFalse(DailyEngine.report(later, calendar: calendar).nightPending, "after 14:00 the night is no longer pending")
    }

    func testTimeZoneChangeKeepsOneReportPerDay() {
        // The same samples read in another time zone still give one night per wake day.
        let generator = DemoDataGenerator(endDay: end, calendar: calendar)
        let samples = consecutiveDays(7, endingOn: end).flatMap { generator.sleepSamples(forWakeDay: $0) }
        let la = TestCalendars.losAngeles
        let nights = SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: la)
        XCTAssertEqual(nights.count, 7)
        XCTAssertEqual(Set(nights.map { $0.wakeDay }).count, 7)
    }

    func testTrendsReport() throws {
        let generator = DemoDataGenerator(endDay: end, calendar: calendar)
        let data = fixture(generator, days: 90)
        let scores = consecutiveDays(90, endingOn: end).map { DailyScores(day: $0, sleep: 80, recovery: 60, effort: 50) }
        let report = TrendsEngine.report(endingOn: end, scores: scores, days: data.summaries, nights: data.nights,
                                         profile: generator.profile, calendar: calendar)
        XCTAssertEqual(report.sleep30, 80)
        XCTAssertEqual(report.recovery30, 60)
        XCTAssertEqual(report.effort30, 50)
        XCTAssertEqual(report.areas.map { $0.kind }, [.sleepHealth, .heartHealth, .activity])
        let sleepArea = try XCTUnwrap(report.areas.first)
        XCTAssertEqual(sleepArea.avg30, 80)
        XCTAssertEqual(sleepArea.band, .thriving)
        XCTAssertEqual(report.areas[1].band, .steady)
        XCTAssertTrue(sleepArea.supportingText.hasPrefix("Average sleep"))
        XCTAssertTrue(report.areas[2].supportingText.hasPrefix("Step average"))
        let vitality = try XCTUnwrap(report.vitality)
        XCTAssertTrue((0...100).contains(vitality))
        XCTAssertFalse(report.story.headline.contains("{"))
        XCTAssertFalse(report.story.body.contains("{"))

        let empty = TrendsEngine.report(endingOn: end, scores: [], days: [], nights: [], profile: ProfileInputs(), calendar: calendar)
        XCTAssertNil(empty.vitality)
        XCTAssertTrue(empty.areas.isEmpty)
        XCTAssertFalse(empty.story.body.isEmpty)
    }
}
