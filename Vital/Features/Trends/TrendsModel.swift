import SwiftUI
import VitalCore

nonisolated enum TrendsSpan: Hashable, CaseIterable, Sendable {
    case quarter, year

    var label: LocalizedStringKey {
        switch self {
        case .quarter: "90D"
        case .year: "1Y"
        }
    }
}

/// A score bubble on the horizon (moon = sleep, heart = recovery, flame = effort).
nonisolated struct TrendsBubble: Identifiable, Hashable, Sendable {
    let kind: MetricKind
    let score: Int
    var id: MetricKind { kind }

    var symbol: String {
        switch kind {
        case .sleep: "moon.fill"
        case .effort: "flame.fill"
        default: "heart.fill"
        }
    }

    var colour: Color {
        switch kind {
        case .sleep: Theme.sleep
        case .effort: Theme.effort
        default: Theme.ink(.restingHeartRate)
        }
    }
}

/// Everything the Trends tab reloads on.
nonisolated struct TrendsLoadKey: Hashable, Sendable {
    var span: TrendsSpan
    var updated: Date?
}

@Observable
final class TrendsModel {
    var span: TrendsSpan = .quarter

    private(set) var report: TrendsReport?
    private(set) var bubbles: [TrendsBubble] = []
    private(set) var milestones: [MilestoneState] = []
    private(set) var isLoaded = false

    private let calendar = Calendar.current

    var vitalityBand: Band? { report?.vitality.map { Band(score: $0) } }
    var foundCount: Int { milestones.filter { $0.unlockedOn != nil }.count }

    func load(services: AppServices) async {
        let repository = services.repository
        let today = DayMath.startOfDay(.now, calendar: calendar)
        let trends = await repository.trends(endingOn: today)
        report = trends
        milestones = await repository.milestones()
        switch span {
        case .quarter:
            bubbles = Self.bubbles(sleep: trends.sleep30 ?? area(.sleepHealth, in: trends),
                                   recovery: trends.recovery30 ?? area(.heartHealth, in: trends),
                                   effort: trends.effort30 ?? area(.activity, in: trends))
        case .year:
            let history = await repository.scoreHistory(days: 365, endingOn: today)
            bubbles = Self.bubbles(sleep: Self.average(history.compactMap(\.sleep)),
                                   recovery: Self.average(history.compactMap(\.recovery)),
                                   effort: Self.average(history.compactMap(\.effort)))
        }
        isLoaded = true
    }

    private func area(_ kind: AreaKind, in report: TrendsReport) -> Int? {
        report.areas.first { $0.kind == kind }?.avg30
    }

    private static func bubbles(sleep: Int?, recovery: Int?, effort: Int?) -> [TrendsBubble] {
        var result: [TrendsBubble] = []
        if let sleep { result.append(TrendsBubble(kind: .sleep, score: sleep)) }
        if let recovery { result.append(TrendsBubble(kind: .recovery, score: recovery)) }
        if let effort { result.append(TrendsBubble(kind: .effort, score: effort)) }
        return result
    }

    private static func average(_ values: [Int]) -> Int? {
        guard !values.isEmpty else { return nil }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        return Int(mean.rounded())
    }
}
