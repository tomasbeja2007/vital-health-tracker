import Foundation
import VitalCore

/// A device or app that wrote samples into Apple Health.
nonisolated struct HealthSource: Sendable, Hashable, Codable {
    var id: String
    var name: String
}

/// Why a query could not run. Never "denied": read access cannot be inspected.
nonisolated enum HealthDataError: Error, Sendable {
    /// The device is locked and Health's database is protected; keep cached values and retry on unlock.
    case locked
    case unavailable
}

/// Everything the app reads from Apple Health, already mapped into VitalCore value types.
/// Implemented by `HealthKitDataSource` (real) and `DemoHealthDataSource` (seeded generator).
/// Ranges are half-open `[from, to)`; day-keyed results use the local start of day.
nonisolated protocol HealthDataSource: Sendable {
    var isAvailable: Bool { get }
    var isDemo: Bool { get }
    /// Shows the system sheet when needed. Returns normally whether or not the user allowed anything.
    func requestAuthorization() async throws
    /// True when the system sheet would still be shown (`.shouldRequest`).
    func shouldRequestAuthorization() async -> Bool
    func daySummaries(from start: Date, to end: Date) async throws -> [DaySummary]
    func sleepSamples(from start: Date, to end: Date) async throws -> [SleepSample]
    func heartSamples(from start: Date, to end: Date) async throws -> [HeartSample]
    func workouts(from start: Date, to end: Date) async throws -> [WorkoutSummary]
    func dailyMaxHeartRates(from start: Date, to end: Date) async throws -> [Date: Double]
    /// Sources that wrote this metric (most recent first is not guaranteed).
    func sourceNames(for metric: MetricKind) async -> [HealthSource]
    /// Lifetime nights with sleep data, total steps and the first date anything was recorded.
    func lifetimeTotals() async throws -> LifetimeTotals
    /// Year of birth from Health's characteristic, if shared.
    func birthYear() -> Int?
}

/// Totals for the onboarding history reveal and Settings.
nonisolated struct LifetimeTotals: Sendable, Hashable {
    var nights: Int
    var steps: Double
    var since: Date?
}

/// One milestone with its unlock date (nil while locked) and live progress.
nonisolated struct MilestoneState: Sendable, Identifiable, Hashable {
    var kind: MilestoneKind
    var unlockedOn: Date?
    var progress: MilestoneProgress
    var id: MilestoneKind { kind }
}
