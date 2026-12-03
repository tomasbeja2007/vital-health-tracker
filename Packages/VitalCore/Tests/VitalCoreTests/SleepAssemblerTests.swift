import XCTest
@testable import VitalCore

final class SleepAssemblerTests: XCTestCase {
    let calendar = TestCalendars.newYork

    /// Watch-style staged night: in bed for the whole span, asleep from +10 min, one deep and one REM block.
    func stagedNight(bed: Date, wake: Date, source: String = "watch") -> [SleepSample] {
        [
            sample(bed, wake, .inBed, source: source),
            sample(bed.addingTimeInterval(600), wake, .core, source: source),
            sample(bed.addingTimeInterval(3600), bed.addingTimeInterval(7200), .deep, source: source),
            sample(wake.addingTimeInterval(-7200), wake.addingTimeInterval(-3600), .rem, source: source),
        ]
    }

    func testNightAcrossMidnightBelongsToWakeDay() throws {
        let samples = stagedNight(bed: makeDate(2026, 3, 9, 23), wake: makeDate(2026, 3, 10, 7))
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10, 12), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.wakeDay, makeDate(2026, 3, 10))
        XCTAssertEqual(night.bedtime, makeDate(2026, 3, 9, 23))
        XCTAssertEqual(night.wakeTime, makeDate(2026, 3, 10, 7))
        XCTAssertEqual(night.asleepMinutes, 470, accuracy: 0.001)
        XCTAssertNil(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 9), samples: samples, preferredSourceID: nil, calendar: calendar))
        let all = SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: calendar)
        XCTAssertEqual(all.map { $0.wakeDay }, [makeDate(2026, 3, 10)])
    }

    func testNapsAreNotTheMainNight() throws {
        var samples = stagedNight(bed: makeDate(2026, 3, 9, 23), wake: makeDate(2026, 3, 10, 7))
        samples.append(sample(makeDate(2026, 3, 10, 13), makeDate(2026, 3, 10, 14), .asleepUnspecified))
        samples.append(sample(makeDate(2026, 3, 10, 15), makeDate(2026, 3, 10, 16, 30), .asleepUnspecified))
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.wakeTime, makeDate(2026, 3, 10, 7))
        XCTAssertEqual(night.asleepMinutes, 470, accuracy: 0.001)
        XCTAssertEqual(SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: calendar).count, 1)

        let napOnly = [sample(makeDate(2026, 3, 12, 11), makeDate(2026, 3, 12, 12, 30), .asleepUnspecified)]
        XCTAssertNil(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 12), samples: napOnly, preferredSourceID: nil, calendar: calendar))
        XCTAssertTrue(SleepAssembler.nights(from: napOnly, preferredSourceID: nil, calendar: calendar).isEmpty)
    }

    func testNightStartingAfterMidnight() throws {
        let samples = [sample(makeDate(2026, 3, 10, 1, 30), makeDate(2026, 3, 10, 9), .asleepUnspecified)]
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.bedtime, makeDate(2026, 3, 10, 1, 30))
        XCTAssertEqual(night.asleepMinutes, 450, accuracy: 0.001)
        XCTAssertNil(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 11), samples: samples, preferredSourceID: nil, calendar: calendar))
    }

    func testDSTForwardNightIsOneHourShorter() throws {
        let samples = [sample(makeDate(2026, 3, 7, 23), makeDate(2026, 3, 8, 7), .asleepUnspecified)]
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 8), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.wakeDay, makeDate(2026, 3, 8))
        XCTAssertEqual(night.inBedMinutes, 420, accuracy: 0.001)
    }

    func testDSTBackNightIsOneHourLonger() throws {
        let samples = [sample(makeDate(2026, 10, 31, 23), makeDate(2026, 11, 1, 7), .asleepUnspecified)]
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 11, 1), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.inBedMinutes, 540, accuracy: 0.001)
        XCTAssertEqual(SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: calendar).map { $0.wakeDay }, [makeDate(2026, 11, 1)])
    }

    func testStagedSourceBeatsLongerUnstagedSource() throws {
        var samples = stagedNight(bed: makeDate(2026, 3, 9, 23), wake: makeDate(2026, 3, 10, 7))
        samples.append(sample(makeDate(2026, 3, 9, 22, 30), makeDate(2026, 3, 10, 7, 30), .asleepUnspecified, source: "iphone", name: "iPhone"))
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.sourceID, "watch")
        XCTAssertTrue(night.hasStages)
    }

    func testWatchAndOuraOverlappingPicksOneSourceNeverSums() throws {
        var samples = stagedNight(bed: makeDate(2026, 3, 9, 23), wake: makeDate(2026, 3, 10, 7))
        samples.append(sample(makeDate(2026, 3, 9, 22, 30), makeDate(2026, 3, 10, 7, 30), .core, source: "oura", name: "Oura"))
        samples.append(sample(makeDate(2026, 3, 10, 1), makeDate(2026, 3, 10, 2), .deep, source: "oura", name: "Oura"))

        let auto = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(auto.sourceID, "oura", "both staged: most asleep minutes wins")
        XCTAssertEqual(auto.asleepMinutes, 540, accuracy: 0.001, "never the sum of both sources")

        let preferred = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: "watch", calendar: calendar))
        XCTAssertEqual(preferred.sourceID, "watch")
        XCTAssertEqual(preferred.asleepMinutes, 470, accuracy: 0.001)

        let missingPreference = SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: "whoop", calendar: calendar)
        XCTAssertEqual(missingPreference?.sourceID, "oura")
    }

    func testOverlapsInsideOneSourceAreResolved() throws {
        let samples = [
            sample(makeDate(2026, 3, 9, 23), makeDate(2026, 3, 10, 7), .inBed),
            sample(makeDate(2026, 3, 9, 23, 15), makeDate(2026, 3, 10, 3), .core),
            sample(makeDate(2026, 3, 9, 23, 15), makeDate(2026, 3, 10, 3), .core),           // duplicate
            sample(makeDate(2026, 3, 10, 1), makeDate(2026, 3, 10, 2), .deep),               // inside core
            sample(makeDate(2026, 3, 10, 3), makeDate(2026, 3, 10, 6, 45), .asleepUnspecified),
            sample(makeDate(2026, 3, 10, 4), makeDate(2026, 3, 10, 4, 10), .awake),
        ]
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertEqual(night.segments.map { $0.stage }, [.inBed, .core, .deep, .core, .asleepUnspecified, .awake, .asleepUnspecified, .inBed])
        XCTAssertEqual(night.asleepMinutes, 440, accuracy: 0.001)
        XCTAssertEqual(night.inBedMinutes, 480, accuracy: 0.001)
        XCTAssertEqual(night.interruptions, 1)
        XCTAssertTrue(night.hasStages)
        for (a, b) in zip(night.segments, night.segments.dropFirst()) {
            XCTAssertLessThanOrEqual(a.end, b.start, "segments never overlap")
        }
    }

    func testLegacyAsleepUnspecifiedOnly() throws {
        let samples = [sample(makeDate(2026, 3, 9, 23), makeDate(2026, 3, 10, 6), .asleepUnspecified, source: "app", name: "Sleep App")]
        let night = try XCTUnwrap(SleepAssembler.night(forWakeDay: makeDate(2026, 3, 10), samples: samples, preferredSourceID: nil, calendar: calendar))
        XCTAssertFalse(night.hasStages)
        XCTAssertEqual(night.asleepMinutes, 420, accuracy: 0.001)
    }

    func testTimeZoneChangeMidWeek() {
        // Three nights slept in New York, then four in Los Angeles, each 23:00 → 07:00 local.
        var samples: [SleepSample] = []
        for index in 0..<7 {
            let zone = index < 3 ? TestCalendars.newYork : TestCalendars.losAngeles
            let bed = makeDate(2026, 2, 1 + index, 23, 0, calendar: zone)
            let wake = makeDate(2026, 2, 2 + index, 7, 0, calendar: zone)
            samples.append(sample(bed, wake, .asleepUnspecified))
        }
        for zone in [TestCalendars.losAngeles, TestCalendars.newYork] {
            let nights = SleepAssembler.nights(from: samples, preferredSourceID: nil, calendar: zone)
            XCTAssertEqual(nights.count, 7)
            XCTAssertEqual(nights.map { zone.component(.day, from: $0.wakeDay) }, [2, 3, 4, 5, 6, 7, 8])
            XCTAssertTrue(nights.allSatisfy { abs($0.asleepMinutes - 480) < 0.001 })
        }
    }
}
