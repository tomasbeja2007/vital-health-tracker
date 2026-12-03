import SwiftUI
import VitalCore

/// A card on the Vitals tab.
struct VitalsCardItem: Identifiable {
    let reading: VitalsReading
    let route: Route
    var kind: MetricKind { reading.kind }
    var id: MetricKind { reading.kind }
}

/// A metric with nothing to show for the day, with a one-line hint.
struct VitalsMissingItem: Identifiable, Hashable {
    let kind: MetricKind
    let hint: String
    var id: MetricKind { kind }
}

/// Everything the Vitals tab reloads on.
nonisolated struct VitalsLoadKey: Hashable, Sendable {
    var day: Date
    var imperial: Bool
    var goals: [String]
    var updated: Date?
}

@Observable
final class VitalsModel {
    private(set) var cards: [VitalsCardItem] = []
    private(set) var missing: [VitalsMissingItem] = []
    private(set) var monitor: HealthMonitorResult?
    private(set) var headline = ""
    private(set) var isEarlyEstimate = false
    private(set) var isLoaded = false

    private let calendar = Calendar.current

    func load(services: AppServices) async {
        let repository = services.repository
        let day = services.selectedDay
        let units = VitalsUnits(mode: services.settings.units)
        let report = await repository.report(for: day)
        let scoreBaselineMap = await scoreBaselines(repository: repository, day: day)
        var built: [VitalsCardItem] = []
        var absent: [VitalsMissingItem] = []

        for kind in VitalsCatalog.vitalsOrder(goals: services.settings.goals) {
            let rawBaseline = await baseline(kind, report: report, scores: scoreBaselineMap, repository: repository, day: day)
            let raw = await value(kind, report: report, repository: repository, day: day)
            let item = report.healthMonitor.items.first { $0.metric == kind }
            if let reading = VitalsReading(kind: kind, raw: raw, rawBaseline: rawBaseline, units: units,
                                           suggested: report.suggestedEffort, within: item?.isWithin) {
                built.append(VitalsCardItem(reading: reading, route: Self.route(kind, day: day)))
            } else {
                absent.append(VitalsMissingItem(kind: kind, hint: VitalsMissingHint.text(kind, report: report, baseline: rawBaseline, units: units)))
            }
        }

        cards = built
        missing = absent
        monitor = report.healthMonitor
        headline = VitalsHeadline.make(monitor: report.healthMonitor, steps: built.first { $0.kind == .steps }?.reading)
        isEarlyEstimate = report.calibration == .earlyEstimate
        isLoaded = true
    }

    static func route(_ kind: MetricKind, day: Date) -> Route {
        switch kind {
        case .recovery: .recovery(day)
        case .sleep: .sleep(day)
        case .effort: .effort(day)
        case .hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .vo2Max, .weight, .cycleDay: .metric(kind, day)
        }
    }

    // MARK: - Values

    private func value(_ kind: MetricKind, report: DailyReport, repository: HealthRepository, day: Date) async -> Double? {
        switch kind {
        case .recovery: return report.scores.recovery.map(Double.init)
        case .sleep: return report.scores.sleep.map(Double.init)
        case .effort: return report.scores.effort.map(Double.init)
        case .vo2Max, .weight:
            // Sparse metrics: show the latest reading from the last 30 days.
            if let today = report.summary?.value(of: kind) { return today }
            return await repository.series(kind, days: 30, endingOn: day).last?.value
        case .hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .cycleDay:
            return report.summary?.value(of: kind)
        }
    }

    private func baseline(_ kind: MetricKind, report: DailyReport, scores: [MetricKind: Baseline],
                          repository: HealthRepository, day: Date) async -> Baseline? {
        if VitalsCatalog.isScore(kind) { return scores[kind] }
        if let item = report.healthMonitor.items.first(where: { $0.metric == kind }), let baseline = item.baseline {
            return baseline
        }
        return await repository.baseline(kind, on: day)
    }

    /// Score baselines from the 30 days before `day` (today never counts toward its own baseline).
    private func scoreBaselines(repository: HealthRepository, day: Date) async -> [MetricKind: Baseline] {
        let previous = DayMath.adding(days: -1, to: day, calendar: calendar)
        let history = await repository.scoreHistory(days: 30, endingOn: previous)
        var result: [MetricKind: Baseline] = [:]
        result[.recovery] = Baseline(values: history.compactMap(\.recovery).map(Double.init))
        result[.sleep] = Baseline(values: history.compactMap(\.sleep).map(Double.init))
        result[.effort] = Baseline(values: history.compactMap(\.effort).map(Double.init))
        return result
    }
}
