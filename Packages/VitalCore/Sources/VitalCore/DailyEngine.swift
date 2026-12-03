import Foundation

public struct MetricPoint: Sendable, Hashable, Codable {
    public var day: Date
    public var value: Double

    public init(day: Date, value: Double) {
        self.day = day
        self.value = value
    }
}

public struct DailyScores: Sendable, Hashable, Codable {
    public var day: Date
    public var sleep: Int?
    public var recovery: Int?
    /// 0–100; nil when there was neither heart-rate nor active-energy data.
    public var effort: Int?

    public init(day: Date, sleep: Int? = nil, recovery: Int? = nil, effort: Int? = nil) {
        self.day = day
        self.sleep = sleep
        self.recovery = recovery
        self.effort = effort
    }
}

public struct EngineInput: Sendable {
    public var day: Date
    /// At least 90 days of history including `day` (fewer is fine; baselines just shrink).
    public var days: [DaySummary]
    public var nights: [NightSleep]
    /// Heart-rate samples of `day` only.
    public var heartSamples: [HeartSample]
    /// Workouts of `day` only.
    public var workouts: [WorkoutSummary]
    public var previousDayEffort: Int?
    /// Recovery scores of earlier days (used for the 7-day trend).
    public var recentRecovery: [Date: Int]
    public var profile: ProfileInputs
    public var now: Date

    public init(day: Date, days: [DaySummary], nights: [NightSleep], heartSamples: [HeartSample] = [], workouts: [WorkoutSummary] = [],
                previousDayEffort: Int? = nil, recentRecovery: [Date: Int] = [:], profile: ProfileInputs = ProfileInputs(), now: Date = Date()) {
        self.day = day
        self.days = days
        self.nights = nights
        self.heartSamples = heartSamples
        self.workouts = workouts
        self.previousDayEffort = previousDayEffort
        self.recentRecovery = recentRecovery
        self.profile = profile
        self.now = now
    }
}

public struct DailyReport: Sendable, Hashable {
    public var day: Date
    public var calibration: Calibration
    public var nightPending: Bool
    public var night: NightSleep?
    public var sleep: SleepResult?
    public var recovery: RecoveryResult?
    public var effort: EffortResult
    public var suggestedEffort: ClosedRange<Int>?
    public var workouts: [WorkoutEffort]
    public var healthMonitor: HealthMonitorResult
    public var stress: StressResult?
    public var bedtime: BedtimeSuggestion?
    public var headline: Insight
    public var summary: DaySummary?
    public var scores: DailyScores
    public var timeOfDay: TimeOfDay
    /// The filled context behind `headline`; pass it to `InsightSelector.pick` for detail-screen insights.
    public var insightContext: InsightContext

    public init(day: Date, calibration: Calibration, nightPending: Bool, night: NightSleep?, sleep: SleepResult?, recovery: RecoveryResult?,
                effort: EffortResult, suggestedEffort: ClosedRange<Int>?, workouts: [WorkoutEffort], healthMonitor: HealthMonitorResult,
                stress: StressResult?, bedtime: BedtimeSuggestion?, headline: Insight, summary: DaySummary?, scores: DailyScores,
                timeOfDay: TimeOfDay, insightContext: InsightContext = InsightContext()) {
        self.day = day
        self.calibration = calibration
        self.nightPending = nightPending
        self.night = night
        self.sleep = sleep
        self.recovery = recovery
        self.effort = effort
        self.suggestedEffort = suggestedEffort
        self.workouts = workouts
        self.healthMonitor = healthMonitor
        self.stress = stress
        self.bedtime = bedtime
        self.headline = headline
        self.summary = summary
        self.scores = scores
        self.timeOfDay = timeOfDay
        self.insightContext = insightContext
    }
}

/// Computes everything Today needs for one day. Pure: same input → same report.
public enum DailyEngine {
    public static func report(_ input: EngineInput, calendar: Calendar) -> DailyReport {
        let day = calendar.startOfDay(for: input.day)
        var summaries: [Date: DaySummary] = [:]
        for item in input.days { summaries[calendar.startOfDay(for: item.day)] = item }
        let summary = summaries[day]
        func past(_ count: Int) -> [DaySummary] {
            DayMath.pastDays(before: day, from: 1, through: count, calendar: calendar).compactMap { summaries[$0] }
        }
        let past30 = past(30)
        let past90 = past(90)

        // Nights
        let sortedNights = input.nights.sorted { $0.wakeDay < $1.wakeDay }
        let night = sortedNights.last(where: { calendar.isDate($0.wakeDay, inSameDayAs: day) })
        let windowStart = DayMath.adding(days: -30, to: day, calendar: calendar)
        let nightsUpToDay = sortedNights.filter { calendar.startOfDay(for: $0.wakeDay) <= day }
        let previousNights = nightsUpToDay.filter { calendar.startOfDay(for: $0.wakeDay) < day }
        let calibration = Calibration(points: nightsUpToDay.filter { $0.wakeDay >= windowStart && $0.inBedMinutes > 0 }.count)
        let nightWindow = DayMath.nightWindow(forWakeDay: day, calendar: calendar)
        let nightPending = night == nil && calendar.isDate(input.now, inSameDayAs: day) && input.now < nightWindow.end
        let threeDaysBack = DayMath.adding(days: -3, to: day, calendar: calendar)
        let lastThree = previousNights.filter { $0.wakeDay >= threeDaysBack }

        // Sleep
        let need = SleepNeed.minutes(override: input.profile.sleepNeedOverride, previousDayEffort: input.previousDayEffort, recentNights: lastThree)
        var sleep: SleepResult?
        if calibration.hasScore, let night {
            sleep = SleepScorer.score(night: night, needMinutes: need, recentNights: previousNights, calendar: calendar)
        }

        // Recovery
        let hrvHistory = past30.compactMap { $0.hrv }
        let rhrHistory = past30.compactMap { $0.restingHeartRate }
        let respHistory = past30.compactMap { $0.respiratoryRate }
        var recovery: RecoveryResult?
        if calibration.hasScore {
            recovery = RecoveryScorer.score(hrv: summary?.hrv, hrvHistory: hrvHistory, restingHR: summary?.restingHeartRate,
                                            restingHRHistory: rhrHistory, sleepScore: sleep?.score,
                                            respiratoryRate: summary?.respiratoryRate, respiratoryHistory: respHistory)
        }

        // Effort
        let rhrBaseline = Baseline(values: rhrHistory)
        let resting = summary?.restingHeartRate ?? rhrBaseline?.median ?? 60
        var maxima = past90.compactMap { $0.maxHeartRate }
        if let todayMax = summary?.maxHeartRate { maxima.append(todayMax) }
        let maxHR = MaxHeartRate.estimate(observedDailyMaxima: maxima, age: input.profile.age(on: day, calendar: calendar))
        let zones = HeartRateZones(resting: resting, max: maxHR)
        let hasHeartSamples = !input.heartSamples.isEmpty
        let effort: EffortResult
        if hasHeartSamples {
            effort = EffortScorer.score(heartSamples: input.heartSamples, zones: zones)
        } else {
            effort = EffortScorer.scoreFromMovement(activeEnergy: summary?.activeEnergy,
                                                    baseline: Baseline(values: past30.compactMap { $0.activeEnergy }))
        }
        let effortKnown = hasHeartSamples || summary?.activeEnergy != nil
        let effortValue: Int? = effortKnown ? effort.score : nil
        let suggested = recovery.map { EffortScorer.suggestedRange(for: $0.band) }
        let workouts = input.workouts.sorted { $0.start < $1.start }.map {
            EffortScorer.workoutEffort($0, heartSamples: input.heartSamples, zones: zones)
        }

        // Vitals, stress, bedtime
        let monitor = HealthMonitor.evaluate(day: day, days: input.days, calendar: calendar)
        let stressResting: Double? = summary?.restingHeartRate ?? rhrBaseline?.median
        let stress = StressScorer.evaluate(heartSamples: input.heartSamples, restingHR: stressResting, workouts: input.workouts, calendar: calendar)
        let tonightNeed = SleepNeed.minutes(override: input.profile.sleepNeedOverride, previousDayEffort: effortValue,
                                            recentNights: nightsUpToDay.filter { $0.wakeDay > threeDaysBack })
        let bedtime = BedtimePlanner.suggest(recentNights: Array(nightsUpToDay.suffix(14)), needMinutes: tonightNeed, calendar: calendar)

        // Insight
        var recoveryByDay: [Date: Int] = [:]
        for (date, score) in input.recentRecovery { recoveryByDay[calendar.startOfDay(for: date)] = score }
        if let recovery { recoveryByDay[day] = recovery.score }
        let outside = monitor.items.filter { !$0.isWithin }
        var nightsRemaining: Int?
        if case .calibrating(let remaining) = calibration { nightsRemaining = remaining }
        let hrvBaseline = summary?.hrv.flatMap { value in
            Baseline(values: hrvHistory.filter { $0.sourceID == value.sourceID }.map { $0.value })
        }
        let context = InsightContext(
            name: input.profile.name.isEmpty ? nil : input.profile.name,
            recovery: recovery?.score, recoveryBand: recovery?.band,
            sleep: sleep?.score, sleepBand: sleep?.band,
            effort: effortValue, suggestedEffort: suggested,
            hrv: summary?.hrv?.value, hrvBaseline: hrvBaseline?.median,
            rhr: summary?.restingHeartRate, rhrBaseline: rhrBaseline?.median,
            resp: summary?.respiratoryRate, respBaseline: Baseline(values: respHistory)?.median,
            asleepMinutes: night?.asleepMinutes, needMinutes: need,
            bedtimeMinutes: bedtime?.bedtimeMinutes,
            consistentBedtimeStreak: MilestoneEvaluator.consistentBedtimeStreak(nights: nightsUpToDay, calendar: calendar),
            outsideMetrics: outside.map { $0.metric },
            outsideDays: outside.map { $0.consecutiveOutsideDays }.max(),
            trendDirection: weekTrend(recoveryByDay, endingOn: day, calendar: calendar),
            steps: summary?.steps, stepsBaseline: Baseline(values: past30.compactMap { $0.steps })?.median,
            nightsRemaining: nightsRemaining)
        let slot: InsightSlot
        if !calibration.hasScore {
            slot = .calibrating
        } else if nightPending {
            slot = .nightPending
        } else {
            slot = .dailyHeadline
        }
        let headline = InsightSelector.pick(slot, context: context, date: day, calendar: calendar)

        return DailyReport(day: day, calibration: calibration, nightPending: nightPending, night: night, sleep: sleep, recovery: recovery,
                           effort: effort, suggestedEffort: suggested, workouts: workouts, healthMonitor: monitor, stress: stress,
                           bedtime: bedtime, headline: headline, summary: summary,
                           scores: DailyScores(day: day, sleep: sleep?.score, recovery: recovery?.score, effort: effortValue),
                           timeOfDay: TimeOfDay(date: input.now, calendar: calendar), insightContext: context)
    }

    /// Mean of the 7 days ending on `day` vs the 7 before: > +3 up, < −3 down, else flat. Nil with < 3 values in either week.
    public static func weekTrend(_ scores: [Date: Int], endingOn day: Date, calendar: Calendar) -> TrendDirection? {
        let recent = DayMath.pastDays(before: day, from: 0, through: 6, calendar: calendar).compactMap { scores[$0] }
        let prior = DayMath.pastDays(before: day, from: 7, through: 13, calendar: calendar).compactMap { scores[$0] }
        return direction(recent: recent.map { Double($0) }, prior: prior.map { Double($0) }, threshold: 3, minimumCount: 3)
    }

    static func direction(recent: [Double], prior: [Double], threshold: Double, minimumCount: Int) -> TrendDirection? {
        guard recent.count >= minimumCount, prior.count >= minimumCount,
              let a = Stats.mean(recent), let b = Stats.mean(prior) else { return nil }
        let difference = a - b
        if difference > threshold { return .up }
        if difference < -threshold { return .down }
        return .flat
    }
}
