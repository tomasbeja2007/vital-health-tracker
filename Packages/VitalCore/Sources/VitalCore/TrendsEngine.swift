import Foundation

public enum AreaKind: String, Sendable, Codable, CaseIterable, Hashable {
    case sleepHealth, heartHealth, activity
}

public struct AreaScore: Sendable, Hashable, Identifiable {
    public var kind: AreaKind
    public var avg30: Int
    public var avg60: Int
    /// Median of the daily area values over the last 90 days.
    public var baseline: Int
    public var band: Band
    public var supportingText: String
    public var id: AreaKind { kind }

    public init(kind: AreaKind, avg30: Int, avg60: Int, baseline: Int, band: Band, supportingText: String) {
        self.kind = kind
        self.avg30 = avg30
        self.avg60 = avg60
        self.baseline = baseline
        self.band = band
        self.supportingText = supportingText
    }
}

public struct TrendsReport: Sendable, Hashable {
    public var vitality: Int?
    public var areas: [AreaScore]
    public var story: Insight
    public var sleep30: Int?
    public var recovery30: Int?
    public var effort30: Int?

    public init(vitality: Int?, areas: [AreaScore], story: Insight, sleep30: Int?, recovery30: Int?, effort30: Int?) {
        self.vitality = vitality
        self.areas = areas
        self.story = story
        self.sleep30 = sleep30
        self.recovery30 = recovery30
        self.effort30 = effort30
    }
}

/// The long view: 30-day averages, Vitality, three areas and the serif story.
public enum TrendsEngine {
    public static func report(endingOn day: Date, scores: [DailyScores], days: [DaySummary], nights: [NightSleep],
                              profile: ProfileInputs, calendar: Calendar) -> TrendsReport {
        let end = calendar.startOfDay(for: day)
        var scoreByDay: [Date: DailyScores] = [:]
        for item in scores { scoreByDay[calendar.startOfDay(for: item.day)] = item }
        var summaryByDay: [Date: DaySummary] = [:]
        for item in days { summaryByDay[calendar.startOfDay(for: item.day)] = item }

        let last30 = DayMath.pastDays(before: end, from: 0, through: 29, calendar: calendar)
        let prior30 = DayMath.pastDays(before: end, from: 30, through: 59, calendar: calendar)
        let last60 = last30 + prior30
        let last90 = DayMath.pastDays(before: end, from: 0, through: 89, calendar: calendar)
        let startOf30 = last30.last ?? end

        let sleepSeries: (Date) -> Double? = { date in scoreByDay[date]?.sleep.map { Double($0) } }
        let recoverySeries: (Date) -> Double? = { date in scoreByDay[date]?.recovery.map { Double($0) } }
        let effortSeries: (Date) -> Double? = { date in scoreByDay[date]?.effort.map { Double($0) } }
        let activitySeries: (Date) -> Double? = { date in
            TrendsEngine.activityValue(steps: summaryByDay[date]?.steps, effort: scoreByDay[date]?.effort)
        }

        let sleep30 = rounded(Stats.mean(last30.compactMap(sleepSeries)))
        let recovery30 = rounded(Stats.mean(last30.compactMap(recoverySeries)))
        let effort30 = rounded(Stats.mean(last30.compactMap(effortSeries)))

        // Vitality
        let steps30 = last30.compactMap { summaryByDay[$0]?.steps }
        let vo2 = last90.compactMap { summaryByDay[$0]?.vo2Max }.first
        let vitality = VitalityScorer.score(sleepScores: last30.compactMap { scoreByDay[$0]?.sleep },
                                            recoveryScores: last30.compactMap { scoreByDay[$0]?.recovery },
                                            dailySteps: steps30, vo2Max: vo2, age: profile.age(on: end, calendar: calendar))

        // Areas
        let recentNights = nights.filter { calendar.startOfDay(for: $0.wakeDay) >= startOf30 && calendar.startOfDay(for: $0.wakeDay) <= end }
        let asleepAverage = Stats.mean(recentNights.map { $0.asleepMinutes }.filter { $0 > 0 })
        let rhrAverage = Stats.mean(last30.compactMap { summaryByDay[$0]?.restingHeartRate })
        let stepsAverage = Stats.mean(steps30)

        var areas: [AreaScore] = []
        let sleepText: String = asleepAverage.map { "Average sleep \(VitalFormat.duration(minutes: $0))" } ?? sleep30.map { "Sleep score average \($0)" } ?? ""
        if let area = makeArea(.sleepHealth, series: sleepSeries, last30: last30, last60: last60, last90: last90, text: sleepText) {
            areas.append(area)
        }
        let heartText: String = rhrAverage.map { "Resting heart rate averages \(VitalFormat.number($0)) bpm" } ?? recovery30.map { "Recovery average \($0)%" } ?? ""
        if let area = makeArea(.heartHealth, series: recoverySeries, last30: last30, last60: last60, last90: last90, text: heartText) {
            areas.append(area)
        }
        let activityText: String = stepsAverage.map { "Step average \(VitalFormat.number($0))/day" } ?? effort30.map { "Effort average \($0)%" } ?? ""
        if let area = makeArea(.activity, series: activitySeries, last30: last30, last60: last60, last90: last90, text: activityText) {
            areas.append(area)
        }

        // Story
        let rhrRecent = last30.compactMap { summaryByDay[$0]?.restingHeartRate }
        let rhrPrior = prior30.compactMap { summaryByDay[$0]?.restingHeartRate }
        let context = InsightContext(
            name: profile.name.isEmpty ? nil : profile.name,
            trendDirection: DailyEngine.direction(recent: last30.compactMap(recoverySeries), prior: prior30.compactMap(recoverySeries),
                                                  threshold: 3, minimumCount: 7),
            sleepTrend: DailyEngine.direction(recent: last30.compactMap(sleepSeries), prior: prior30.compactMap(sleepSeries),
                                              threshold: 3, minimumCount: 7),
            rhrTrend: DailyEngine.direction(recent: rhrRecent, prior: rhrPrior, threshold: 1, minimumCount: 7),
            vitality: vitality, sleepAverage: sleep30, recoveryAverage: recovery30, effortAverage: effort30)
        let story = InsightSelector.pick(.trendsStory, context: context, date: end, calendar: calendar)

        return TrendsReport(vitality: vitality, areas: areas, story: story, sleep30: sleep30, recovery30: recovery30, effort30: effort30)
    }

    /// Daily activity area value: steps vs 10,000 (capped at 100) averaged with Effort, whichever exist.
    static func activityValue(steps: Double?, effort: Int?) -> Double? {
        var parts: [Double] = []
        if let steps, steps.isFinite, steps >= 0 { parts.append(min(100, steps / 10_000 * 100)) }
        if let effort { parts.append(Double(effort)) }
        return Stats.mean(parts)
    }

    static func makeArea(_ kind: AreaKind, series: (Date) -> Double?, last30: [Date], last60: [Date], last90: [Date], text: String) -> AreaScore? {
        guard let avg30 = rounded(Stats.mean(last30.compactMap(series))) else { return nil }
        let avg60 = rounded(Stats.mean(last60.compactMap(series))) ?? avg30
        let baseline = rounded(Stats.median(last90.compactMap(series))) ?? avg30
        return AreaScore(kind: kind, avg30: avg30, avg60: avg60, baseline: baseline, band: Band(score: avg30), supportingText: text)
    }

    static func rounded(_ value: Double?) -> Int? {
        guard let value, value.isFinite else { return nil }
        return Int(value.rounded())
    }
}
