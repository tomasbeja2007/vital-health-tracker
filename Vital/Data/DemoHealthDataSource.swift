import Foundation
import VitalCore

/// Sample data for the Simulator, screenshots, previews and "Explore with sample data".
/// Wraps VitalCore's seeded `DemoDataGenerator` (400 believable days ending today).
nonisolated struct DemoHealthDataSource: HealthDataSource {
    static let dayCount = 400
    static let demoSource = HealthSource(id: DemoDataGenerator.sourceID, name: DemoDataGenerator.sourceName)

    let seed: UInt64
    let endDay: Date
    let generator: DemoDataGenerator
    let calendar: Calendar
    /// Samples after this instant are hidden (the "current time" of the demo day). nil = real now.
    let cutoff: Date?

    init(seed: UInt64 = 42, endDay: Date, cutoff: Date? = nil, calendar: Calendar = .current) {
        self.seed = seed
        self.endDay = calendar.startOfDay(for: endDay)
        self.calendar = calendar
        self.cutoff = cutoff
        self.generator = DemoDataGenerator(seed: seed, endDay: self.endDay, dayCount: Self.dayCount, calendar: calendar)
    }

    var isAvailable: Bool { true }
    var isDemo: Bool { true }
    var personName: String { generator.personName }

    private var limit: Date { cutoff ?? Date.now }

    func requestAuthorization() async throws {}
    func shouldRequestAuthorization() async -> Bool { false }
    func birthYear() -> Int? { DemoDataGenerator.birthYear }

    func daySummaries(from start: Date, to end: Date) async throws -> [DaySummary] {
        days(from: start, to: end).compactMap { generator.summary(for: $0) }
    }

    func sleepSamples(from start: Date, to end: Date) async throws -> [SleepSample] {
        let upper = min(end, limit)
        let wakeDays = DayMath.days(from: start, to: DayMath.adding(days: 1, to: upper, calendar: calendar), calendar: calendar)
        return wakeDays.flatMap { generator.sleepSamples(forWakeDay: $0) }
            .filter { $0.end > start && $0.end <= upper }
            .sorted { $0.start < $1.start }
    }

    func heartSamples(from start: Date, to end: Date) async throws -> [HeartSample] {
        let upper = min(end, limit)
        return days(from: start, to: upper).flatMap { generator.heartSamples(for: $0) }
            .filter { $0.date >= start && $0.date < upper }
            .sorted { $0.date < $1.date }
    }

    func workouts(from start: Date, to end: Date) async throws -> [WorkoutSummary] {
        let upper = min(end, limit)
        return days(from: start, to: upper).flatMap { generator.workouts(for: $0) }
            .filter { $0.start >= start && $0.end <= upper }
            .sorted { $0.start < $1.start }
    }

    func dailyMaxHeartRates(from start: Date, to end: Date) async throws -> [Date: Double] {
        var result: [Date: Double] = [:]
        for summary in try await daySummaries(from: start, to: end) {
            if let max = summary.maxHeartRate { result[summary.day] = max }
        }
        return result
    }

    func sourceNames(for metric: MetricKind) async -> [HealthSource] {
        [Self.demoSource]
    }

    func lifetimeTotals() async throws -> LifetimeTotals {
        let first = DayMath.adding(days: -(Self.dayCount - 1), to: endDay, calendar: calendar)
        let all = DayMath.days(from: first, to: endDay, calendar: calendar)
        let steps = all.compactMap { generator.summary(for: $0)?.steps }.reduce(0, +)
        let nights = all.filter { !generator.sleepSamples(forWakeDay: $0).isEmpty }.count
        return LifetimeTotals(nights: nights, steps: steps, since: first)
    }

    /// Local days touched by the half-open range [start, end).
    private func days(from start: Date, to end: Date) -> [Date] {
        guard end > start else { return [] }
        return DayMath.days(from: start, to: end.addingTimeInterval(-1), calendar: calendar)
    }
}
