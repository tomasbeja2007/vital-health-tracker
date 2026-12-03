import Foundation

/// Tonight's sleep need in minutes.
public enum SleepNeed {
    public static let baseMinutes: Double = 480
    public static let highEffortThreshold = 70
    public static let highEffortBonus: Double = 30
    public static let maximumRepayment: Double = 60

    /// Base 8 h (or the manual override), +30 min after a day with Effort ≥ 70 %, plus a third of the
    /// shortfall of the last 3 nights (capped at 60 min). `recentNights` are the nights before the one being planned.
    public static func minutes(override manualOverride: Double?, previousDayEffort: Int?, recentNights: [NightSleep]) -> Double {
        let base: Double
        if let manual = manualOverride, manual.isFinite {
            base = Stats.clamp(manual, 360...720)
        } else {
            base = baseMinutes
        }
        var need = base
        if let effort = previousDayEffort, effort >= highEffortThreshold { need += highEffortBonus }
        let lastThree = recentNights.sorted { $0.wakeDay > $1.wakeDay }.prefix(3)
        let deficit = lastThree.reduce(0.0) { $0 + max(0, base - $1.asleepMinutes) }
        need += min(maximumRepayment, deficit / 3)
        return need
    }
}

public struct SleepResult: Sendable, Hashable {
    public var score: Int
    public var band: Band
    public var durationScore: Int
    public var efficiencyScore: Int
    public var consistencyScore: Int?
    public var restorativeScore: Int?
    public var interruptionScore: Int
    public var stagesAvailable: Bool
    public var needMinutes: Double
    public var debtMinutes: Double
    public var consistencyPercent: Int?

    public init(score: Int, band: Band, durationScore: Int, efficiencyScore: Int, consistencyScore: Int?, restorativeScore: Int?,
                interruptionScore: Int, stagesAvailable: Bool, needMinutes: Double, debtMinutes: Double, consistencyPercent: Int?) {
        self.score = score
        self.band = band
        self.durationScore = durationScore
        self.efficiencyScore = efficiencyScore
        self.consistencyScore = consistencyScore
        self.restorativeScore = restorativeScore
        self.interruptionScore = interruptionScore
        self.stagesAvailable = stagesAvailable
        self.needMinutes = needMinutes
        self.debtMinutes = debtMinutes
        self.consistencyPercent = consistencyPercent
    }
}

/// Sleep 0–100: duration 40 · efficiency 20 · consistency 15 · restorative 15 · interruptions 10.
/// Missing components (no stages, too few nights for consistency) are dropped and the rest re-weighted.
public enum SleepScorer {
    public static let durationWeight = 40.0
    public static let efficiencyWeight = 20.0
    public static let consistencyWeight = 15.0
    public static let restorativeWeight = 15.0
    public static let interruptionWeight = 10.0
    public static let restorativeTarget = 0.40

    public static func score(night: NightSleep, needMinutes: Double, recentNights: [NightSleep], calendar: Calendar) -> SleepResult? {
        guard night.inBedMinutes > 0, !night.segments.isEmpty else { return nil }
        let asleep = night.asleepMinutes
        let need = needMinutes.isFinite ? max(needMinutes, 60) : SleepNeed.baseMinutes

        let duration = Stats.clamp(asleep / need, 0...1) * 100
        let efficiency = Stats.clamp((night.efficiency - 0.65) / 0.30, 0...1) * 100
        let consistency = consistencyPercent(night: night, recentNights: recentNights, calendar: calendar)
        var restorative: Double?
        if night.hasStages && asleep > 0 {
            restorative = Stats.clamp((night.restorativeMinutes / asleep) / restorativeTarget, 0...1) * 100
        }
        let interruptions = max(0, 100 - 15 * Double(night.interruptions))

        var weighted = duration * durationWeight + efficiency * efficiencyWeight + interruptions * interruptionWeight
        var totalWeight = durationWeight + efficiencyWeight + interruptionWeight
        if let consistency {
            weighted += Double(consistency) * consistencyWeight
            totalWeight += consistencyWeight
        }
        if let restorative {
            weighted += restorative * restorativeWeight
            totalWeight += restorativeWeight
        }
        let score = toScore(weighted / totalWeight)
        return SleepResult(score: score, band: Band(score: score), durationScore: toScore(duration), efficiencyScore: toScore(efficiency),
                           consistencyScore: consistency, restorativeScore: restorative.map { toScore($0) },
                           interruptionScore: toScore(interruptions), stagesAvailable: night.hasStages,
                           needMinutes: need, debtMinutes: max(0, need - asleep), consistencyPercent: consistency)
    }

    /// 0–100 from the standard deviation of bedtime and wake time across this night and the
    /// previous 6 days' nights. SD ≤ 15 min → 100, SD ≥ 90 min → 0. Nil with fewer than 3 nights.
    public static func consistencyPercent(night: NightSleep, recentNights: [NightSleep], calendar: Calendar) -> Int? {
        let windowStart = DayMath.adding(days: -6, to: calendar.startOfDay(for: night.wakeDay), calendar: calendar)
        let prior = recentNights.filter { $0.wakeDay < night.wakeDay && $0.wakeDay >= windowStart }
        let all = [night] + prior
        guard all.count >= 3 else { return nil }
        let beds = all.map { DayMath.minutesSinceNoon($0.bedtime, calendar: calendar) }
        let wakes = all.map { DayMath.minutesSinceMidnight($0.wakeTime, calendar: calendar) }
        guard let bedSD = Stats.standardDeviation(beds), let wakeSD = Stats.standardDeviation(wakes) else { return nil }
        let spread = (bedSD + wakeSD) / 2
        return toScore(Stats.clamp((90 - spread) / 75, 0...1) * 100)
    }

    static func toScore(_ value: Double) -> Int {
        guard value.isFinite else { return 0 }
        return Int(Stats.clamp(value.rounded(), 0...100))
    }
}
