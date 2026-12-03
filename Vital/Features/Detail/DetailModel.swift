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
            slot = .effortDetail
        }
        guard !Task.isCancelled else { return }
        report = current
        history = scores
        nights = recentNights
        baselines = bases
        insight = DetailInsights.pick(slot, report: current, name: services.settings.profile.name,
                                      recoveryAverage: recoveryAverage)
        isLoaded = true
    }
}

enum DetailInsights {
    /// Picks a deterministic library insight for a detail slot from the day's numbers.
    static func pick(_ slot: InsightSlot, report: DailyReport, name: String, recoveryAverage: Int?) -> Insight {
        let contributors = report.recovery?.contributors ?? []
        func baseline(_ kind: MetricKind) -> Double? {
            contributors.first { $0.metric == kind }?.baseline?.median
        }
        let context = InsightContext(
            name: name.isEmpty ? nil : name,
            recovery: report.recovery?.score, recoveryBand: report.recovery?.band,
            sleep: report.sleep?.score, sleepBand: report.sleep?.band,
            effort: report.effort.score, suggestedEffort: report.suggestedEffort,
            hrv: report.summary?.hrv?.value, hrvBaseline: baseline(.hrv),
            rhr: report.summary?.restingHeartRate, rhrBaseline: baseline(.restingHeartRate),
            resp: report.summary?.respiratoryRate, respBaseline: baseline(.respiratoryRate),
            asleepMinutes: report.night?.asleepMinutes, needMinutes: report.sleep?.needMinutes,
            bedtimeMinutes: report.bedtime?.bedtimeMinutes,
            steps: report.summary?.steps,
            recoveryAverage: recoveryAverage)
        return InsightSelector.pick(slot, context: context, date: report.day, calendar: .current)
    }
}
