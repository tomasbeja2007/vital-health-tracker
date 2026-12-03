import SwiftUI
import VitalCore

nonisolated enum MetricDetailSpan: Int, CaseIterable, Hashable, Sendable {
    case week = 7, month = 30, quarter = 90, year = 365

    var label: LocalizedStringKey {
        switch self {
        case .week: "7D"
        case .month: "30D"
        case .quarter: "90D"
        case .year: "1Y"
        }
    }
}

nonisolated struct MetricDetailPoint: Identifiable, Hashable, Sendable {
    let day: Date
    let value: Double
    var id: Date { day }
}

@Observable
final class MetricDetailModel {
    let kind: MetricKind
    let day: Date
    var span: MetricDetailSpan = .month

    private(set) var reading: VitalsReading?
    private(set) var points: [MetricDetailPoint] = []
    private(set) var source: String?
    private(set) var units = VitalsUnits(mode: .metric)
    private(set) var isLoaded = false

    private var scale = VitalsScale()
    private var headerLoaded = false
    private let calendar = Calendar.current

    init(kind: MetricKind, day: Date) {
        self.kind = kind
        self.day = day
    }

    /// Faint chart band: median ± 1 spread, in display units.
    var band: ClosedRange<Double>? { reading?.baseline?.band }

    var rangeText: String {
        guard let reading, let range = reading.rangeText else { return String(localized: "Your range is still building") }
        if kind == .effort {
            let percentRange = range + "%"
            return String(localized: "Suggested \(percentRange)")
        }
        if kind == .wristTemperature { return String(localized: "Your range \(range) \(reading.unitText)") }
        return String(localized: "Your range \(range)")
    }

    var medianText: String? {
        guard let reading, let baseline = reading.baseline else { return nil }
        if kind == .wristTemperature { return String(localized: "Change from your usual") }
        return String(localized: "30-day median \(units.formatWithUnit(baseline.median, kind))")
    }

    var sourceText: String {
        if let source { return String(localized: "From \(source)") }
        if VitalsCatalog.isScore(kind) { return String(localized: "Calculated by \(Brand.name) from your Apple Health data") }
        return String(localized: "From Apple Health")
    }

    func load(services: AppServices) async {
        let repository = services.repository
        if !headerLoaded || units != VitalsUnits(mode: services.settings.units) {
            await loadHeader(repository: repository, units: VitalsUnits(mode: services.settings.units))
        }
        points = await series(repository: repository, days: span.rawValue)
        isLoaded = true
    }

    private func loadHeader(repository: HealthRepository, units: VitalsUnits) async {
        self.units = units
        var raw: Double?
        var rawBaseline: Baseline?
        var suggested: ClosedRange<Int>?
        if VitalsCatalog.isScore(kind) {
            let report = await repository.report(for: day)
            raw = Self.score(kind, in: report.scores)
            suggested = report.suggestedEffort
            let previous = DayMath.adding(days: -1, to: day, calendar: calendar)
            let history = await repository.scoreHistory(days: 30, endingOn: previous)
            rawBaseline = Baseline(values: history.compactMap { Self.score(kind, in: $0) })
        } else {
            let window = (kind == .vo2Max || kind == .weight) ? 30 : 1
            let recent = await repository.series(kind, days: window, endingOn: day)
            raw = recent.last?.value
            rawBaseline = await repository.baseline(kind, on: day)
        }
        scale = units.scale(for: kind, reference: rawBaseline?.median ?? raw)
        reading = VitalsReading(kind: kind, raw: raw, rawBaseline: rawBaseline, units: units, suggested: suggested)
        source = await repository.sourceName(for: kind)
        headerLoaded = true
    }

    private func series(repository: HealthRepository, days: Int) async -> [MetricDetailPoint] {
        if VitalsCatalog.isScore(kind) {
            let history = await repository.scoreHistory(days: days, endingOn: day)
            return history.compactMap { scores in
                Self.score(kind, in: scores).map { MetricDetailPoint(day: scores.day, value: $0) }
            }
        }
        if kind == .wristTemperature, reading == nil { return [] }
        let raw = await repository.series(kind, days: days, endingOn: day)
        return raw.map { MetricDetailPoint(day: $0.day, value: scale.apply($0.value)) }
    }

    private static func score(_ kind: MetricKind, in scores: DailyScores) -> Double? {
        switch kind {
        case .recovery: scores.recovery.map(Double.init)
        case .sleep: scores.sleep.map(Double.init)
        case .effort: scores.effort.map(Double.init)
        case .hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .vo2Max, .weight, .cycleDay: nil
        }
    }
}
