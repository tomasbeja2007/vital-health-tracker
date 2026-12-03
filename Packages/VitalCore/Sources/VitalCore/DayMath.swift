import Foundation

/// DST-safe calendar arithmetic. Days are always stepped with `Calendar`, never with 86,400 seconds.
public enum DayMath {
    public static func startOfDay(_ date: Date, calendar: Calendar) -> Date {
        calendar.startOfDay(for: date)
    }

    public static func adding(days: Int, to date: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// Every local day from `from` to `to`, inclusive, as start-of-day dates. Empty when `to` is earlier.
    public static func days(from: Date, to: Date, calendar: Calendar) -> [Date] {
        let first = calendar.startOfDay(for: from)
        let last = calendar.startOfDay(for: to)
        guard first <= last else { return [] }
        var result: [Date] = []
        var offset = 0
        while offset <= 100_000 {
            let next = calendar.startOfDay(for: adding(days: offset, to: first, calendar: calendar))
            if next > last { break }
            if result.last != next { result.append(next) }
            offset += 1
        }
        return result
    }

    /// The window whose sleep belongs to `day` (the wake day): 18:00 the previous day → 14:00 on the day.
    public static func nightWindow(forWakeDay day: Date, calendar: Calendar) -> DateInterval {
        let wake = calendar.startOfDay(for: day)
        let previous = adding(days: -1, to: wake, calendar: calendar)
        let start = date(on: previous, hour: 18, minute: 0, calendar: calendar)
        let end = date(on: wake, hour: 14, minute: 0, calendar: calendar)
        return DateInterval(start: start, end: max(start, end))
    }

    /// Wall-clock minutes since local midnight (0..<1440, fractional seconds included).
    public static func minutesSinceMidnight(_ date: Date, calendar: Calendar) -> Double {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        return Double(components.hour ?? 0) * 60 + Double(components.minute ?? 0) + Double(components.second ?? 0) / 60
    }

    /// Wall-clock minutes since local noon (0..<1440). Bedtimes either side of midnight stay comparable:
    /// 22:00 → 600, 00:30 → 750.
    public static func minutesSinceNoon(_ date: Date, calendar: Calendar) -> Double {
        let shifted = (minutesSinceMidnight(date, calendar: calendar) - 720).truncatingRemainder(dividingBy: 1440)
        return shifted < 0 ? shifted + 1440 : shifted
    }

    /// The local wall-clock time `hour:minute` on the calendar day of `day`.
    public static func date(on day: Date, hour: Int, minute: Int, calendar: Calendar) -> Date {
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.hour = hour
        components.minute = minute
        components.second = 0
        return calendar.date(from: components) ?? day
    }

    /// Wall-clock time `minutes` after local midnight of `day`; negative values land on earlier days
    /// (−55 → 23:05 the previous day), values ≥ 1440 on later days.
    public static func date(on day: Date, minutesFromMidnight minutes: Int, calendar: Calendar) -> Date {
        let dayOffset = Int((Double(minutes) / 1440).rounded(.down))
        let within = minutes - dayOffset * 1440
        let base = adding(days: dayOffset, to: calendar.startOfDay(for: day), calendar: calendar)
        return date(on: base, hour: within / 60, minute: within % 60, calendar: calendar)
    }

    /// Whole calendar days from the day of `from` to the day of `to` (negative when `to` is earlier).
    public static func dayCount(from: Date, to: Date, calendar: Calendar) -> Int {
        let a = calendar.startOfDay(for: from)
        let b = calendar.startOfDay(for: to)
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// The `count` days ending `offset` days before `day` (most recent first): offsets `from...through`.
    static func pastDays(before day: Date, from first: Int, through last: Int, calendar: Calendar) -> [Date] {
        guard first <= last else { return [] }
        let anchor = calendar.startOfDay(for: day)
        return (first...last).map { calendar.startOfDay(for: adding(days: -$0, to: anchor, calendar: calendar)) }
    }
}
