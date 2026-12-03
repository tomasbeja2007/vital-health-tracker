import Foundation

public struct BedtimeSuggestion: Sendable, Hashable {
    /// Minutes since midnight, 0..<1440.
    public var bedtimeMinutes: Int
    /// Minutes since midnight, 0..<1440.
    public var usualWakeMinutes: Int
    public var needMinutes: Int

    public init(bedtimeMinutes: Int, usualWakeMinutes: Int, needMinutes: Int) {
        self.bedtimeMinutes = bedtimeMinutes
        self.usualWakeMinutes = usualWakeMinutes
        self.needMinutes = needMinutes
    }
}

/// Suggested bedtime = usual wake (median of the last 14 nights) − sleep need − 15 minutes to fall asleep.
public enum BedtimePlanner {
    public static let fallAsleepMinutes = 15
    public static let minimumNights = 3

    public static func suggest(recentNights: [NightSleep], needMinutes: Double, calendar: Calendar) -> BedtimeSuggestion? {
        let recent = Array(recentNights.sorted { $0.wakeDay > $1.wakeDay }.prefix(14))
        guard recent.count >= minimumNights, needMinutes.isFinite, needMinutes > 0,
              let wake = Stats.median(recent.map { DayMath.minutesSinceMidnight($0.wakeTime, calendar: calendar) }) else { return nil }
        let usualWake = Int(wake.rounded()) % 1440
        let need = Int(needMinutes.rounded())
        let bedtime = ((usualWake - need - fallAsleepMinutes) % 1440 + 1440) % 1440
        return BedtimeSuggestion(bedtimeMinutes: bedtime, usualWakeMinutes: usualWake, needMinutes: need)
    }
}
