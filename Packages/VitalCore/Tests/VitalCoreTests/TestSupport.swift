import Foundation
@testable import VitalCore

enum TestCalendars {
    static func make(_ identifier: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: identifier) ?? TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    static let newYork = make("America/New_York")
    static let losAngeles = make("America/Los_Angeles")
    static let utc = make("UTC")
}

/// A local wall-clock date in `calendar`'s time zone.
func makeDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0,
              calendar: Calendar = TestCalendars.newYork) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

func sample(_ start: Date, _ end: Date, _ stage: SleepStage, source: String = "watch", name: String = "Apple Watch") -> SleepSample {
    SleepSample(start: start, end: end, stage: stage, sourceID: source, sourceName: name)
}

struct Part {
    var minutes: Double
    var stage: SleepStage
    init(_ minutes: Double, _ stage: SleepStage) {
        self.minutes = minutes
        self.stage = stage
    }
}

/// A night built from consecutive parts starting at `bed`.
func makeNight(wakeDay: Date, bed: Date, parts: [Part], source: String = "watch") -> NightSleep {
    var cursor = bed
    var segments: [SleepStageSegment] = []
    for part in parts {
        let end = cursor.addingTimeInterval(part.minutes * 60)
        segments.append(SleepStageSegment(start: cursor, end: end, stage: part.stage))
        cursor = end
    }
    return NightSleep(wakeDay: wakeDay, sourceID: source, sourceName: source, bedtime: bed, wakeTime: cursor, segments: segments)
}

/// A plain night: bedtime at `bedMinutes` relative to the wake day's midnight (−60 = 23:00 the evening before),
/// asleep (unspecified) until 07:00.
func simpleNight(wakeDay: Date, bedMinutes: Int, wakeMinutes: Int = 420, calendar: Calendar = TestCalendars.newYork) -> NightSleep {
    let day = calendar.startOfDay(for: wakeDay)
    let bed = DayMath.date(on: day, minutesFromMidnight: bedMinutes, calendar: calendar)
    let wake = DayMath.date(on: day, minutesFromMidnight: wakeMinutes, calendar: calendar)
    return NightSleep(wakeDay: day, sourceID: "watch", sourceName: "Apple Watch", bedtime: bed, wakeTime: wake,
                      segments: [SleepStageSegment(start: bed, end: wake, stage: .asleepUnspecified)])
}

/// `count` consecutive start-of-day dates ending on `last`, oldest first.
func consecutiveDays(_ count: Int, endingOn last: Date, calendar: Calendar = TestCalendars.newYork) -> [Date] {
    (0..<count).reversed().map { calendar.startOfDay(for: DayMath.adding(days: -$0, to: last, calendar: calendar)) }
}
