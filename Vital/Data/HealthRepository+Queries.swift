import Foundation
import VitalCore

extension HealthRepository {
    /// Daily values, oldest first, days without data omitted. HRV keeps only the most recent source.
    func series(_ metric: MetricKind, days: Int, endingOn day: Date) async -> [MetricPoint] {
        let last = calendar.startOfDay(for: day)
        let first = DayMath.adding(days: -(max(days, 1) - 1), to: last, calendar: calendar)
        await loadIfNeeded()
        if let score = Self.scoreValue(metric) {
            await ensureScores(from: first, through: last)
            return DayMath.days(from: first, to: last, calendar: calendar).compactMap { date in
                scores[date].flatMap(score).map { MetricPoint(day: date, value: Double($0)) }
            }
        }
        await ensureHistory(covering: first)
        let summaries = history.days(from: first, through: last)
        let hrvSource = metric == .hrv ? summaries.last(where: { $0.hrv != nil })?.hrv?.sourceID : nil
        return summaries.compactMap { summary in
            if let hrvSource, summary.hrv?.sourceID != hrvSource { return nil }
            return summary.value(of: metric).map { MetricPoint(day: summary.day, value: $0) }
        }
    }

    /// Rolling 30-day baseline strictly before `day`. HRV only from the same source as that day's value.
    func baseline(_ metric: MetricKind, on day: Date) async -> Baseline? {
        let day = calendar.startOfDay(for: day)
        let first = DayMath.adding(days: -30, to: day, calendar: calendar)
        let last = DayMath.adding(days: -1, to: day, calendar: calendar)
        await loadIfNeeded()
        if let score = Self.scoreValue(metric) {
            await ensureScores(from: first, through: last)
            let values = DayMath.days(from: first, to: last, calendar: calendar).compactMap { date in
                scores[date].flatMap(score).map { (day: date, value: Double($0)) }
            }
            return Baseline.rolling(values, before: day, window: 30, calendar: calendar)
        }
        await ensureHistory(covering: day)
        let window = history.days(from: first, through: day)
        let source = window.last(where: { $0.hrv != nil })?.hrv?.sourceID
        let values: [(day: Date, value: Double)] = window.compactMap { summary in
            if metric == .hrv, summary.hrv?.sourceID != source { return nil }
            return summary.value(of: metric).map { (day: summary.day, value: $0) }
        }
        return Baseline.rolling(values, before: day, window: 30, calendar: calendar)
    }

    /// The device or app that feeds a metric, e.g. "Apple Watch".
    func sourceName(for metric: MetricKind) async -> String? {
        await loadIfNeeded()
        switch metric {
        case .hrv, .recovery:
            if let name = history.days.last(where: { $0.hrv != nil })?.hrv?.sourceName { return name }
        case .sleep:
            if let name = history.nights.last?.sourceName { return name }
        default:
            break
        }
        if let cached = sourceNameCache[metric] { return cached }
        let sources = await source.sourceNames(for: metric)
        let name = sources.first(where: { $0.name.localizedCaseInsensitiveContains("watch") })?.name ?? sources.first?.name
        if let name { sourceNameCache[metric] = name }
        return name
    }

    private static func scoreValue(_ metric: MetricKind) -> ((DailyScores) -> Int?)? {
        switch metric {
        case .recovery: return { $0.recovery }
        case .sleep: return { $0.sleep }
        case .effort: return { $0.effort }
        default: return nil
        }
    }
}
