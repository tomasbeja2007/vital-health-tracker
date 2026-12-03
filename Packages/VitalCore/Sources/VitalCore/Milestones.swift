import Foundation

public enum MilestoneKind: String, Sendable, Codable, CaseIterable, Identifiable, Hashable {
    case firstNight, sevenBedtimes, thirtyDays, thrivingWeek, hundredKSteps, hrvHigh
    public var id: String { rawValue }
}

public struct MilestoneProgress: Sendable, Hashable {
    public var kind: MilestoneKind
    /// 0…1.
    public var fraction: Double
    /// The best value reached so far (nights, streak, days, 7-day average, 7-day steps, HRV ms).
    public var best: Double?
    public var target: Double

    public init(kind: MilestoneKind, fraction: Double, best: Double?, target: Double) {
        self.kind = kind
        self.fraction = fraction
        self.best = best
        self.target = target
    }
}

/// Milestone rules (exact thresholds):
/// - firstNight: the first night with any sleep.
/// - sevenBedtimes: 7 nights on consecutive days, each bedtime within 30 minutes of the run's median.
/// - thirtyDays: 30 distinct days with data (a night, steps, resting HR or HRV).
/// - thrivingWeek: 7 consecutive days (≥ 5 of them scored) averaging Recovery ≥ 67.
/// - hundredKSteps: ≥ 100,000 steps in 7 consecutive days.
/// - hrvHigh: an HRV value above every earlier value of the same source, once ≥ 30 earlier values exist.
public enum MilestoneEvaluator {
    public static let consistentNights = 7
    public static let bedtimeToleranceMinutes = 30.0
    public static let dataDaysTarget = 30
    public static let thrivingAverage = 67.0
    public static let thrivingMinimumScoredDays = 5
    public static let weeklyStepsTarget = 100_000.0
    public static let hrvHistoryRequired = 30

    /// Only milestones not in `alreadyUnlocked`, each with the day it was first achieved.
    public static func evaluate(nights: [NightSleep], days: [DaySummary], recoveryScores: [Date: Int],
                                alreadyUnlocked: Set<MilestoneKind>, calendar: Calendar) -> [MilestoneKind: Date] {
        var result: [MilestoneKind: Date] = [:]
        for kind in MilestoneKind.allCases where !alreadyUnlocked.contains(kind) {
            if let date = achievedDate(kind, nights: nights, days: days, recoveryScores: recoveryScores, calendar: calendar) {
                result[kind] = date
            }
        }
        return result
    }

    public static func progress(_ kind: MilestoneKind, nights: [NightSleep], days: [DaySummary], recoveryScores: [Date: Int],
                                calendar: Calendar) -> MilestoneProgress {
        let achieved = achievedDate(kind, nights: nights, days: days, recoveryScores: recoveryScores, calendar: calendar) != nil
        switch kind {
        case .firstNight:
            let count = Double(nights.filter { $0.asleepMinutes > 0 }.count)
            return make(kind, best: count, target: 1, achieved: achieved)
        case .sevenBedtimes:
            let best = streaks(nights, calendar: calendar).map { $0.streak }.max().map { Double($0) }
            return make(kind, best: best, target: Double(consistentNights), achieved: achieved)
        case .thirtyDays:
            return make(kind, best: Double(dataDays(nights: nights, days: days, calendar: calendar).count),
                        target: Double(dataDaysTarget), achieved: achieved)
        case .thrivingWeek:
            let best = weeklyRecoveryAverages(recoveryScores, calendar: calendar).map { $0.average }.max()
            return make(kind, best: best, target: thrivingAverage, achieved: achieved)
        case .hundredKSteps:
            let best = weeklyStepTotals(days, calendar: calendar).map { $0.total }.max()
            return make(kind, best: best, target: weeklyStepsTarget, achieved: achieved)
        case .hrvHigh:
            let progress = hrvProgress(days, calendar: calendar)
            return make(kind, best: progress.recentBest, target: progress.previousHigh, achieved: achieved)
        }
    }

    /// The current run of consistent bedtimes ending at the most recent night (0 without nights).
    public static func consistentBedtimeStreak(nights: [NightSleep], calendar: Calendar) -> Int {
        streaks(nights, calendar: calendar).last?.streak ?? 0
    }

    // MARK: - Rules

    static func achievedDate(_ kind: MilestoneKind, nights: [NightSleep], days: [DaySummary], recoveryScores: [Date: Int],
                             calendar: Calendar) -> Date? {
        switch kind {
        case .firstNight:
            return nights.filter { $0.asleepMinutes > 0 }.map { calendar.startOfDay(for: $0.wakeDay) }.min()
        case .sevenBedtimes:
            return streaks(nights, calendar: calendar).first(where: { $0.streak >= consistentNights })?.day
        case .thirtyDays:
            let sorted = dataDays(nights: nights, days: days, calendar: calendar)
            return sorted.count >= dataDaysTarget ? sorted[dataDaysTarget - 1] : nil
        case .thrivingWeek:
            return weeklyRecoveryAverages(recoveryScores, calendar: calendar).first(where: { $0.average >= thrivingAverage })?.end
        case .hundredKSteps:
            return weeklyStepTotals(days, calendar: calendar).first(where: { $0.total >= weeklyStepsTarget })?.end
        case .hrvHigh:
            return hrvHighDate(days, calendar: calendar)
        }
    }

    static func make(_ kind: MilestoneKind, best: Double?, target: Double, achieved: Bool) -> MilestoneProgress {
        var fraction = 0.0
        if achieved {
            fraction = 1
        } else if let best, target > 0, best.isFinite {
            fraction = Stats.clamp(best / target, 0...1)
        }
        return MilestoneProgress(kind: kind, fraction: fraction, best: best, target: target)
    }

    /// Streak length after each night (oldest first). A night extends the run when it is the next calendar
    /// day and its bedtime is within 30 minutes of the run's median bedtime; otherwise a new run starts.
    static func streaks(_ nights: [NightSleep], calendar: Calendar) -> [(day: Date, streak: Int)] {
        let sorted = nights.sorted { $0.wakeDay < $1.wakeDay }
        var result: [(day: Date, streak: Int)] = []
        var run: [Double] = []
        var previousDay: Date?
        for night in sorted {
            let day = calendar.startOfDay(for: night.wakeDay)
            if let previousDay, calendar.isDate(previousDay, inSameDayAs: day) { continue }
            let bedtime = DayMath.minutesSinceNoon(night.bedtime, calendar: calendar)
            var consecutive = false
            if let previousDay {
                consecutive = calendar.isDate(DayMath.adding(days: 1, to: previousDay, calendar: calendar), inSameDayAs: day)
            }
            if consecutive, let anchor = Stats.median(run), abs(bedtime - anchor) <= bedtimeToleranceMinutes {
                run.append(bedtime)
            } else {
                run = [bedtime]
            }
            previousDay = day
            result.append((day: day, streak: run.count))
        }
        return result
    }

    static func dataDays(nights: [NightSleep], days: [DaySummary], calendar: Calendar) -> [Date] {
        var set = Set<Date>()
        for night in nights where night.inBedMinutes > 0 {
            set.insert(calendar.startOfDay(for: night.wakeDay))
        }
        for summary in days {
            let hasData = (summary.steps ?? 0) > 0 || summary.restingHeartRate != nil || summary.hrv != nil
            if hasData { set.insert(calendar.startOfDay(for: summary.day)) }
        }
        return set.sorted()
    }

    /// Every 7-day window (ending on a scored day) with at least 5 scores, oldest first.
    static func weeklyRecoveryAverages(_ scores: [Date: Int], calendar: Calendar) -> [(end: Date, average: Double)] {
        var normalized: [Date: Int] = [:]
        for (day, score) in scores { normalized[calendar.startOfDay(for: day)] = score }
        var result: [(end: Date, average: Double)] = []
        for end in normalized.keys.sorted() {
            let values = DayMath.pastDays(before: end, from: 0, through: 6, calendar: calendar).compactMap { normalized[$0] }
            guard values.count >= thrivingMinimumScoredDays else { continue }
            result.append((end: end, average: Double(values.reduce(0, +)) / Double(values.count)))
        }
        return result
    }

    /// Step totals of every 7-day window ending on a day with steps, oldest first.
    static func weeklyStepTotals(_ days: [DaySummary], calendar: Calendar) -> [(end: Date, total: Double)] {
        var steps: [Date: Double] = [:]
        for summary in days {
            if let value = summary.steps, value.isFinite, value > 0 { steps[calendar.startOfDay(for: summary.day)] = value }
        }
        return steps.keys.sorted().map { end in
            let total = DayMath.pastDays(before: end, from: 0, through: 6, calendar: calendar).reduce(0.0) { $0 + (steps[$1] ?? 0) }
            return (end: end, total: total)
        }
    }

    static func hrvSeries(_ days: [DaySummary], calendar: Calendar) -> [(day: Date, value: SourcedValue)] {
        days.compactMap { summary -> (day: Date, value: SourcedValue)? in
            guard let hrv = summary.hrv, hrv.value.isFinite else { return nil }
            return (day: calendar.startOfDay(for: summary.day), value: hrv)
        }
        .sorted { $0.day < $1.day }
    }

    static func hrvHighDate(_ days: [DaySummary], calendar: Calendar) -> Date? {
        var history: [String: (count: Int, high: Double)] = [:]
        for entry in hrvSeries(days, calendar: calendar) {
            let source = entry.value.sourceID
            let previous = history[source] ?? (count: 0, high: -Double.infinity)
            if previous.count >= hrvHistoryRequired && entry.value.value > previous.high {
                return entry.day
            }
            history[source] = (count: previous.count + 1, high: max(previous.high, entry.value.value))
        }
        return nil
    }

    /// Best HRV of the latest 7 days vs the high before them (same source as the latest value).
    static func hrvProgress(_ days: [DaySummary], calendar: Calendar) -> (recentBest: Double?, previousHigh: Double) {
        let series = hrvSeries(days, calendar: calendar)
        guard let latest = series.last else { return (recentBest: nil, previousHigh: 0) }
        let sameSource = series.filter { $0.value.sourceID == latest.value.sourceID }
        let cutoff = DayMath.adding(days: -6, to: latest.day, calendar: calendar)
        let recent = sameSource.filter { $0.day >= cutoff }.map { $0.value.value }
        let earlier = sameSource.filter { $0.day < cutoff }.map { $0.value.value }
        return (recentBest: recent.max(), previousHigh: earlier.max() ?? 0)
    }
}
