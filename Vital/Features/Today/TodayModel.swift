import SwiftUI
import Observation
import VitalCore

/// Loads everything the Today tab shows for `services.selectedDay`.
@Observable
final class TodayModel {
    enum Phase: Equatable { case loading, empty, ready }

    private(set) var phase: Phase = .loading
    private(set) var report: DailyReport?
    /// Yesterday's report, only fetched while tonight's night is still pending.
    private(set) var yesterday: DailyReport?
    private(set) var vitality: Int?
    private(set) var hrvPoints: [MetricPoint] = []
    private(set) var rhrPoints: [MetricPoint] = []
    private(set) var hrvBaseline: Baseline?
    private(set) var rhrBaseline: Baseline?

    /// What every load depends on; used as the `.task(id:)` key.
    nonisolated struct LoadKey: Hashable, Sendable {
        var day: Date
        var updated: Date?
        var demo: Bool
        var hasData: Bool
        var loading: Bool
    }

    static func key(_ services: AppServices) -> LoadKey {
        LoadKey(day: services.selectedDay, updated: services.repository.lastUpdated,
                demo: services.isDemoMode, hasData: services.repository.hasAnyData,
                loading: services.repository.isLoading)
    }

    /// Rings show yesterday (dimmed) while today's night is pending.
    var showsYesterday: Bool { report?.nightPending == true && yesterday != nil }
    var ringReport: DailyReport? { showsYesterday ? yesterday : report }

    /// Remaining nights while calibrating, else nil.
    var calibratingRemaining: Int? {
        guard let report, case .calibrating(let remaining) = report.calibration else { return nil }
        return remaining
    }

    var isEarlyEstimate: Bool { ringReport?.calibration == .earlyEstimate }

    /// True when the morning reveal has something to reveal.
    var hasRevealableScores: Bool {
        guard let report, phase == .ready else { return false }
        return report.calibration.hasScore && !report.nightPending && report.recovery != nil
    }

    func load(_ services: AppServices) async {
        let repo = services.repository
        guard repo.hasAnyData || services.isDemoMode else {
            if !repo.isLoading { clear() }
            phase = repo.isLoading ? .loading : .empty
            return
        }
        let calendar = Calendar.current
        let day = services.selectedDay
        if report == nil || report.map({ !calendar.isDate($0.day, inSameDayAs: day) }) == true {
            phase = .loading
        }

        let current = await repo.report(for: day)
        var previous: DailyReport?
        if current.nightPending {
            previous = await repo.report(for: DayMath.adding(days: -1, to: day, calendar: calendar))
        }
        let trends = await repo.trends(endingOn: day)
        let hrv = await repo.series(.hrv, days: 7, endingOn: day)
        let rhr = await repo.series(.restingHeartRate, days: 7, endingOn: day)
        let hrvBase = await repo.baseline(.hrv, on: day)
        let rhrBase = await repo.baseline(.restingHeartRate, on: day)
        guard !Task.isCancelled else { return }

        report = current
        yesterday = previous
        vitality = trends.vitality
        hrvPoints = hrv
        rhrPoints = rhr
        hrvBaseline = hrvBase
        rhrBaseline = rhrBase
        phase = .ready
    }

    private func clear() {
        report = nil
        yesterday = nil
        vitality = nil
        hrvPoints = []
        rhrPoints = []
    }
}
