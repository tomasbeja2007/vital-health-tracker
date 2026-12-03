import Foundation
import VitalCore

/// Locale-aware dates and numbers for Today and the detail screens.
enum TodayFormat {
    /// Clock time in the user's locale ("07:26" or "7:26 AM").
    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// Minutes since midnight shown as a locale clock time on `day`.
    static func time(minutes: Int, on day: Date, calendar: Calendar) -> String {
        let clamped = ((minutes % 1440) + 1440) % 1440
        guard let date = calendar.date(bySettingHour: clamped / 60, minute: clamped % 60, second: 0, of: day) else {
            return VitalFormat.clock(minutesSinceMidnight: clamped)
        }
        return time(date)
    }

    /// "Tuesday, March 10"
    static func longDay(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    /// "Tue, Mar 10"
    static func shortDay(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// "Mar 10"
    static func monthDay(_ day: Date) -> String {
        day.formatted(.dateTime.month(.abbreviated).day())
    }

    static func number(_ value: Double, digits: Int = 0) -> String {
        value.formatted(.number.precision(.fractionLength(digits)))
    }

    static func duration(_ minutes: Double) -> String {
        VitalFormat.duration(minutes: minutes)
    }

    /// Initials for the avatar: first letters of up to two words.
    static func initials(_ name: String) -> String {
        let words = name.split(separator: " ").prefix(2)
        let letters = words.compactMap { $0.first.map { String($0).uppercased() } }.joined()
        return letters.isEmpty ? "·" : letters
    }

    /// A whole greeting sentence per part of day, so translators see complete lines.
    static func greeting(name: String, now: Date, calendar: Calendar) -> String {
        let hour = calendar.component(.hour, from: now)
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let first = trimmed.split(separator: " ").first.map(String.init) ?? ""
        switch (hour, first.isEmpty) {
        case (5..<12, false): return String(localized: "Good morning, \(first)")
        case (5..<12, true): return String(localized: "Good morning")
        case (12..<18, false): return String(localized: "Good afternoon, \(first)")
        case (12..<18, true): return String(localized: "Good afternoon")
        case (_, false): return String(localized: "Good evening, \(first)")
        case (_, true): return String(localized: "Good evening")
        }
    }

    /// Key for "once per day" bookkeeping, e.g. "2026-03-10" (Gregorian, independent of locale).
    static func dayKey(_ day: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: day)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
