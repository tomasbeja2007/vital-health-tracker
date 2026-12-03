import Foundation

public enum TrendDirection: String, Sendable, Codable, CaseIterable, Hashable {
    case up, down, flat
}

/// Where today's Effort sits against the suggested range.
public enum EffortPosition: String, Sendable, Codable, CaseIterable, Hashable {
    case below, within, above
}

public struct Insight: Sendable, Hashable, Identifiable {
    public var id: String
    public var headline: String
    public var body: String

    public init(id: String, headline: String, body: String) {
        self.id = id
        self.headline = headline
        self.body = body
    }
}

public enum InsightSlot: String, Sendable, Codable, CaseIterable, Hashable {
    case dailyHeadline, recoveryDetail, sleepDetail, effortDetail, trendsStory, nightPending, calibrating
}

/// Everything an insight template may refer to. Every field is optional; templates whose
/// placeholders cannot be filled are skipped.
public struct InsightContext: Sendable, Hashable {
    public var name: String?
    public var recovery: Int?
    public var recoveryBand: Band?
    public var sleep: Int?
    public var sleepBand: Band?
    public var effort: Int?
    public var suggestedEffort: ClosedRange<Int>?
    public var hrv: Double?
    public var hrvBaseline: Double?
    public var rhr: Double?
    public var rhrBaseline: Double?
    public var resp: Double?
    public var respBaseline: Double?
    public var asleepMinutes: Double?
    public var needMinutes: Double?
    /// Suggested bedtime, minutes since midnight.
    public var bedtimeMinutes: Int?
    public var consistentBedtimeStreak: Int?
    public var outsideMetrics: [MetricKind]
    public var outsideDays: Int?
    /// Recovery direction (7 days vs the 7 before; 30 vs 30 on Trends).
    public var trendDirection: TrendDirection?
    public var sleepTrend: TrendDirection?
    public var rhrTrend: TrendDirection?
    public var steps: Double?
    public var stepsBaseline: Double?
    public var nightsRemaining: Int?
    public var vitality: Int?
    public var sleepAverage: Int?
    public var recoveryAverage: Int?
    public var effortAverage: Int?

    public init(name: String? = nil, recovery: Int? = nil, recoveryBand: Band? = nil, sleep: Int? = nil, sleepBand: Band? = nil,
                effort: Int? = nil, suggestedEffort: ClosedRange<Int>? = nil, hrv: Double? = nil, hrvBaseline: Double? = nil,
                rhr: Double? = nil, rhrBaseline: Double? = nil, resp: Double? = nil, respBaseline: Double? = nil,
                asleepMinutes: Double? = nil, needMinutes: Double? = nil, bedtimeMinutes: Int? = nil,
                consistentBedtimeStreak: Int? = nil, outsideMetrics: [MetricKind] = [], outsideDays: Int? = nil,
                trendDirection: TrendDirection? = nil, sleepTrend: TrendDirection? = nil, rhrTrend: TrendDirection? = nil,
                steps: Double? = nil, stepsBaseline: Double? = nil, nightsRemaining: Int? = nil, vitality: Int? = nil,
                sleepAverage: Int? = nil, recoveryAverage: Int? = nil, effortAverage: Int? = nil) {
        self.name = name
        self.recovery = recovery
        self.recoveryBand = recoveryBand
        self.sleep = sleep
        self.sleepBand = sleepBand
        self.effort = effort
        self.suggestedEffort = suggestedEffort
        self.hrv = hrv
        self.hrvBaseline = hrvBaseline
        self.rhr = rhr
        self.rhrBaseline = rhrBaseline
        self.resp = resp
        self.respBaseline = respBaseline
        self.asleepMinutes = asleepMinutes
        self.needMinutes = needMinutes
        self.bedtimeMinutes = bedtimeMinutes
        self.consistentBedtimeStreak = consistentBedtimeStreak
        self.outsideMetrics = outsideMetrics
        self.outsideDays = outsideDays
        self.trendDirection = trendDirection
        self.sleepTrend = sleepTrend
        self.rhrTrend = rhrTrend
        self.steps = steps
        self.stepsBaseline = stepsBaseline
        self.nightsRemaining = nightsRemaining
        self.vitality = vitality
        self.sleepAverage = sleepAverage
        self.recoveryAverage = recoveryAverage
        self.effortAverage = effortAverage
    }

    /// Effort against the suggested range; nil when either is unknown.
    public var effortPosition: EffortPosition? {
        guard let effort, let range = suggestedEffort else { return nil }
        if effort < range.lowerBound { return .below }
        if effort > range.upperBound { return .above }
        return .within
    }
}

/// The state a template is written for. Nil requirements match anything; a set requirement fails when the
/// context lacks the value.
public struct InsightCondition: Sendable, Hashable {
    public var recoveryBand: Band?
    public var sleepBand: Band?
    public var trend: TrendDirection?
    public var sleepTrend: TrendDirection?
    public var rhrTrend: TrendDirection?
    public var effort: EffortPosition?
    /// true: at least one vital outside its usual range; false: none.
    public var outsideVitals: Bool?
    public var minOutsideDays: Int?
    public var minBedtimeStreak: Int?
    /// true: asleep at least 30 minutes under need; false: not.
    public var sleepShort: Bool?
    public var hrvAboveBaseline: Bool?
    public var rhrBelowBaseline: Bool?

    public init(recoveryBand: Band? = nil, sleepBand: Band? = nil, trend: TrendDirection? = nil, sleepTrend: TrendDirection? = nil,
                rhrTrend: TrendDirection? = nil, effort: EffortPosition? = nil, outsideVitals: Bool? = nil, minOutsideDays: Int? = nil,
                minBedtimeStreak: Int? = nil, sleepShort: Bool? = nil, hrvAboveBaseline: Bool? = nil, rhrBelowBaseline: Bool? = nil) {
        self.recoveryBand = recoveryBand
        self.sleepBand = sleepBand
        self.trend = trend
        self.sleepTrend = sleepTrend
        self.rhrTrend = rhrTrend
        self.effort = effort
        self.outsideVitals = outsideVitals
        self.minOutsideDays = minOutsideDays
        self.minBedtimeStreak = minBedtimeStreak
        self.sleepShort = sleepShort
        self.hrvAboveBaseline = hrvAboveBaseline
        self.rhrBelowBaseline = rhrBelowBaseline
    }

    /// Number of requirements; more specific templates are favoured.
    public var specificity: Int {
        var count = 0
        if recoveryBand != nil { count += 1 }
        if sleepBand != nil { count += 1 }
        if trend != nil { count += 1 }
        if sleepTrend != nil { count += 1 }
        if rhrTrend != nil { count += 1 }
        if effort != nil { count += 1 }
        if outsideVitals != nil { count += 1 }
        if minOutsideDays != nil { count += 1 }
        if minBedtimeStreak != nil { count += 1 }
        if sleepShort != nil { count += 1 }
        if hrvAboveBaseline != nil { count += 1 }
        if rhrBelowBaseline != nil { count += 1 }
        return count
    }

    public func matches(_ context: InsightContext) -> Bool {
        if let recoveryBand, context.recoveryBand != recoveryBand { return false }
        if let sleepBand, context.sleepBand != sleepBand { return false }
        if let trend, context.trendDirection != trend { return false }
        if let sleepTrend, context.sleepTrend != sleepTrend { return false }
        if let rhrTrend, context.rhrTrend != rhrTrend { return false }
        if let effort, context.effortPosition != effort { return false }
        if let outsideVitals, outsideVitals == context.outsideMetrics.isEmpty { return false }
        if let minOutsideDays {
            guard !context.outsideMetrics.isEmpty, let days = context.outsideDays, days >= minOutsideDays else { return false }
        }
        if let minBedtimeStreak {
            guard let streak = context.consistentBedtimeStreak, streak >= minBedtimeStreak else { return false }
        }
        if let sleepShort {
            guard let asleep = context.asleepMinutes, let need = context.needMinutes else { return false }
            if (asleep <= need - 30) != sleepShort { return false }
        }
        if let hrvAboveBaseline {
            guard let hrv = context.hrv, let baseline = context.hrvBaseline, hrv != baseline else { return false }
            if (hrv > baseline) != hrvAboveBaseline { return false }
        }
        if let rhrBelowBaseline {
            guard let rhr = context.rhr, let baseline = context.rhrBaseline, rhr != baseline else { return false }
            if (rhr < baseline) != rhrBelowBaseline { return false }
        }
        return true
    }
}

/// One hand-written line. `{placeholders}` are filled from the context by `InsightSelector`.
public struct InsightTemplate: Sendable, Hashable, Identifiable {
    public var id: String
    public var slot: InsightSlot
    public var condition: InsightCondition
    /// Higher priority templates win outright when they match (out-of-range vitals).
    public var priority: Int
    public var headline: String
    public var body: String

    public init(_ id: String, _ slot: InsightSlot, when condition: InsightCondition = InsightCondition(), priority: Int = 0,
                headline: String, body: String) {
        self.id = id
        self.slot = slot
        self.condition = condition
        self.priority = priority
        self.headline = headline
        self.body = body
    }

    /// Placeholder keys used in the headline and body.
    public var placeholders: Set<String> {
        InsightSelector.placeholders(in: headline).union(InsightSelector.placeholders(in: body))
    }
}
