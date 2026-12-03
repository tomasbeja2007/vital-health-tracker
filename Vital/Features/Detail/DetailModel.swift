import SwiftUI
import Observation
import VitalCore

/// Loads one day's report plus the history a detail screen needs.
@Observable
final class DetailModel {
    enum Kind { case recovery, sleep, effort }

    private(set) var report: DailyReport?
    /// Oldest first: 30 days for Recovery, 14 for Effort.
    private(set) var history: [DailyScores] = []
    /// Oldest first, up to 30 nights ending on the day (Sleep only).
    private(set) var nights: [NightSleep] = []
    private(set) var baselines: [MetricKind: Baseline] = [:]
    /// Observed daily maximum heart rates for the 90 days before the day (Effort only), as the engine uses.
    private(set) var dailyMaxima: [Double] = []
    private(set) var insight: Insight?
    private(set) var isLoaded = false

    var recoveryAverage: Int? {
        let values = history.compactMap(\.recovery).map(Double.init)
        return Stats.mean(values).map { Int($0.rounded()) }
    }

    func load(_ services: AppServices, day: Date, kind: Kind) async {
        let repo = services.repository
        let current = await repo.report(for: day)
        var scores: [DailyScores] = []
        var recentNights: [NightSleep] = []
        var bases: [MetricKind: Baseline] = [:]
        var maxima: [Double] = []
        let slot: InsightSlot

        switch kind {
        case .recovery:
            scores = await repo.scoreHistory(days: 30, endingOn: day)
            slot = .recoveryDetail
        case .sleep:
            recentNights = await repo.nights(days: 30, endingOn: day)
            bases[.respiratoryRate] = await repo.baseline(.respiratoryRate, on: day)
            scores = await repo.scoreHistory(days: 30, endingOn: day)
            slot = .sleepDetail
        case .effort:
            scores = await repo.scoreHistory(days: 14, endingOn: day)
            for metric in [MetricKind.steps, .activeEnergy, .exerciseMinutes, .restingHeartRate] {
                bases[metric] = await repo.baseline(metric, on: day)
            }
            let calendar = Calendar.current
            let first = DayMath.adding(days: -90, to: day, calendar: calendar)
            let last = DayMath.adding(days: -1, to: day, calendar: calendar)
            maxima = repo.history.days(from: first, through: last).compactMap(\.maxHeartRate)
            slot = .effortDetail
        }
        guard !Task.isCancelled else { return }
        report = current
        history = scores
        nights = recentNights
        baselines = bases
        dailyMaxima = maxima
        insight = DetailInsights.pick(slot, report: current, name: services.settings.profile.name,
                                      recoveryAverage: recoveryAverage)
        isLoaded = true
    }
}

enum DetailInsights {
    /// Picks a deterministic library insight for a detail slot from the engine's filled context.
    static func pick(_ slot: InsightSlot, report: DailyReport, name: String, recoveryAverage: Int?) -> Insight {
        var context = report.insightContext
        if context.name == nil, !name.isEmpty { context.name = name }
        if let recoveryAverage { context.recoveryAverage = recoveryAverage }
        return InsightSelector.pick(slot, context: context, date: report.day, calendar: .current)
    }
}
