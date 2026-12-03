import Foundation

public struct HealthMonitorItem: Sendable, Hashable, Identifiable {
    public var metric: MetricKind
    public var value: Double
    /// Rolling 30-day baseline before the day; nil while there are fewer than 4 earlier values.
    public var baseline: Baseline?
    public var isWithin: Bool
    public var consecutiveOutsideDays: Int
    public var id: MetricKind { metric }

    public init(metric: MetricKind, value: Double, baseline: Baseline?, isWithin: Bool, consecutiveOutsideDays: Int) {
        self.metric = metric
        self.value = value
        self.baseline = baseline
        self.isWithin = isWithin
        self.consecutiveOutsideDays = consecutiveOutsideDays
    }
}

public struct HealthMonitorResult: Sendable, Hashable {
    public var items: [HealthMonitorItem]
    public var withinCount: Int
    public var total: Int
    public var unavailable: [MetricKind]
    /// True when any metric has been outside its usual range for 3 or more consecutive days.
    public var showsDoctorNote: Bool

    public init(items: [HealthMonitorItem], withinCount: Int, total: Int, unavailable: [MetricKind], showsDoctorNote: Bool) {
        self.items = items
        self.withinCount = withinCount
        self.total = total
        self.unavailable = unavailable
        self.showsDoctorNote = showsDoctorNote
    }
}

/// The five monitored vitals: within median ± 2 spreads (wrist temperature: ± 0.5 °C of the median).
/// Metrics without a value today are listed as unavailable and the denominator shrinks.
public enum HealthMonitor {
    public static let temperatureTolerance = 0.5
    public static let doctorNoteDays = 3
    public static let baselineWindow = 30
    static let lookbackDays = 14

    public static func evaluate(day: Date, days: [DaySummary], calendar: Calendar) -> HealthMonitorResult {
        let target = calendar.startOfDay(for: day)
        var byDay: [Date: DaySummary] = [:]
        for summary in days { byDay[calendar.startOfDay(for: summary.day)] = summary }

        var items: [HealthMonitorItem] = []
        var unavailable: [MetricKind] = []
        for metric in MetricKind.monitored {
            guard let today = byDay[target], let value = today.value(of: metric), value.isFinite else {
                unavailable.append(metric)
                continue
            }
            let sourceID = metric == .hrv ? today.hrv?.sourceID : nil
            let baseline = rollingBaseline(metric, before: target, byDay: byDay, sourceID: sourceID, calendar: calendar)
            let within = isWithin(metric, value: value, baseline: baseline)
            let streak = within ? 0 : outsideStreak(metric, endingOn: target, byDay: byDay, sourceID: sourceID, calendar: calendar)
            items.append(HealthMonitorItem(metric: metric, value: value, baseline: baseline, isWithin: within, consecutiveOutsideDays: streak))
        }
        let withinCount = items.filter { $0.isWithin }.count
        let doctor = items.contains { $0.consecutiveOutsideDays >= doctorNoteDays }
        return HealthMonitorResult(items: items, withinCount: withinCount, total: items.count, unavailable: unavailable, showsDoctorNote: doctor)
    }

    public static func isWithin(_ metric: MetricKind, value: Double, baseline: Baseline?) -> Bool {
        guard let baseline else { return true }
        if metric == .wristTemperature {
            return abs(value - baseline.median) <= temperatureTolerance
        }
        return baseline.contains(value)
    }

    static func metricValue(_ metric: MetricKind, in summary: DaySummary?, sourceID: String?) -> Double? {
        guard let summary else { return nil }
        if metric == .hrv, let sourceID, summary.hrv?.sourceID != sourceID { return nil }
        guard let value = summary.value(of: metric), value.isFinite else { return nil }
        return value
    }

    static func rollingBaseline(_ metric: MetricKind, before day: Date, byDay: [Date: DaySummary], sourceID: String?, calendar: Calendar) -> Baseline? {
        let values = DayMath.pastDays(before: day, from: 1, through: baselineWindow, calendar: calendar)
            .compactMap { metricValue(metric, in: byDay[$0], sourceID: sourceID) }
        guard values.count >= Calibration.minimumPoints else { return nil }
        return Baseline(values: values)
    }

    static func outsideStreak(_ metric: MetricKind, endingOn day: Date, byDay: [Date: DaySummary], sourceID: String?, calendar: Calendar) -> Int {
        var count = 0
        for date in DayMath.pastDays(before: day, from: 0, through: lookbackDays - 1, calendar: calendar) {
            guard let value = metricValue(metric, in: byDay[date], sourceID: sourceID),
                  let baseline = rollingBaseline(metric, before: date, byDay: byDay, sourceID: sourceID, calendar: calendar),
                  !isWithin(metric, value: value, baseline: baseline) else { break }
            count += 1
        }
        return count
    }
}
