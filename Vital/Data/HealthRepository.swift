import Foundation
import Observation
import VitalCore

/// The single place features read health data from. Fetches from a `HealthDataSource`, maps to
/// VitalCore values, scores via `ScoreEngine`, and caches (memory + SwiftData `DailyScoreCache`).
/// Derived scores are never truth: every cache is keyed by an input hash and recomputable.
@Observable
final class HealthRepository {
    static let historyDays = ScoreEngine.historyWindow

    var isLoading = false
    var lastUpdated: Date? = nil
    var authorizationRequested: Bool
    var hasAnyData = false
    private(set) var isDemoMode: Bool
    /// True while Health is locked (device locked); cached values stay on screen.
    private(set) var isHealthLocked = false
    /// Milestones unlocked by the latest evaluation that have not been revealed yet (E consumes + clears).
    var newlyUnlocked: [MilestoneKind] = []
    /// Preview/DEBUG: prefer demo data whose today lands in this Recovery band.
    var demoBand: Band? = nil

    @ObservationIgnored let settings: AppSettings
    @ObservationIgnored let persistence: PersistenceStore
    @ObservationIgnored var source: any HealthDataSource
    @ObservationIgnored var demoKey: String? = nil
    @ObservationIgnored var history: HealthHistory
    @ObservationIgnored var hasLoadedOnce = false
    @ObservationIgnored var loadTask: Task<Void, Never>? = nil
    @ObservationIgnored var reportTasks: [Date: Task<DailyReport, Never>] = [:]
    @ObservationIgnored var reports: [Date: DailyReport] = [:]
    @ObservationIgnored var trendsCache: [Date: TrendsReport] = [:]
    @ObservationIgnored var scores: [Date: DailyScores] = [:]
    @ObservationIgnored var scoreHashes: [Date: String] = [:]
    @ObservationIgnored var heartCache: [Date: [HeartSample]] = [:]
    @ObservationIgnored var sourceNameCache: [MetricKind: String] = [:]
    @ObservationIgnored var lifetime: LifetimeTotals? = nil
    @ObservationIgnored var demoUnlocked: [MilestoneKind: Date] = [:]
    @ObservationIgnored var currentDay: Date
    @ObservationIgnored var observers: [any NSObjectProtocol] = []
    /// Called when the local day rolls over (old, new) so AppServices can move `selectedDay`.
    @ObservationIgnored var onDayChange: ((Date, Date) -> Void)? = nil
    /// Called after every successful refresh with today's report (notifications).
    @ObservationIgnored var onRefresh: ((DailyReport) -> Void)? = nil

    init(settings: AppSettings, persistence: PersistenceStore, demoMode: Bool, defaults: UserDefaults = .standard) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        self.settings = settings
        self.persistence = persistence
        self.isDemoMode = demoMode
        self.authorizationRequested = demoMode || defaults.bool(forKey: AppSettings.Keys.healthRequested)
        self.currentDay = today
        self.history = .empty(at: today)
        self.source = demoMode ? DemoHealthDataSource(endDay: today, calendar: calendar) : HealthKitDataSource()
        startObservingClock()
    }

    var calendar: Calendar { Calendar.current }
    var profile: ProfileInputs { settings.profile }
    var today: Date { calendar.startOfDay(for: now) }

    /// The engine's "now". With a forced time of day (DEBUG) it is a fixed time today.
    var now: Date {
        let real = Date.now
        guard let forced = settings.forcedTimeOfDay else { return real }
        let minutes = switch forced {
        case .dawn: 7 * 60 + 45
        case .day: 12 * 60 + 30
        case .dusk: 18 * 60 + 45
        case .night: 22 * 60 + 30
        }
        return DayMath.date(on: real, minutesFromMidnight: minutes, calendar: calendar)
    }

    // MARK: Public API (CONTRACT §4)

    func report(for day: Date) async -> DailyReport {
        let day = calendar.startOfDay(for: day)
        await loadIfNeeded()
        if let cached = reports[day] { return cached }
        if let running = reportTasks[day] { return await running.value }
        let task = Task { await self.computeReport(for: day) }
        reportTasks[day] = task
        let result = await task.value
        reportTasks[day] = nil
        reports[day] = result
        return result
    }

    func trends(endingOn day: Date) async -> TrendsReport {
        let day = calendar.startOfDay(for: day)
        await loadIfNeeded()
        if let cached = trendsCache[day] { return cached }
        let list = await scoreHistory(days: 90, endingOn: day)
        let result = await ScoreEngine.trends(endingOn: day, scores: list, history: history, profile: profile, calendar: calendar)
        trendsCache[day] = result
        return result
    }

    func scoreHistory(days: Int, endingOn day: Date) async -> [DailyScores] {
        let last = calendar.startOfDay(for: day)
        let first = DayMath.adding(days: -(max(days, 1) - 1), to: last, calendar: calendar)
        await loadIfNeeded()
        await ensureScores(from: first, through: last)
        return DayMath.days(from: first, to: last, calendar: calendar).compactMap { scores[$0] }
    }

    func nights(days: Int, endingOn day: Date) async -> [NightSleep] {
        let last = calendar.startOfDay(for: day)
        let first = DayMath.adding(days: -(max(days, 1) - 1), to: last, calendar: calendar)
        await loadIfNeeded()
        await ensureHistory(covering: first)
        return history.nights(from: first, through: last)
    }

    func lifetimeTotals() async -> LifetimeTotals {
        if let lifetime { return lifetime }
        do {
            let totals = try await source.lifetimeTotals()
            lifetime = totals
            return totals
        } catch {
            let steps = history.days.compactMap(\.steps).reduce(0, +)
            return LifetimeTotals(nights: history.nights.count, steps: steps, since: history.nights.first?.wakeDay)
        }
    }

    func sleepSources() async -> [(id: String, name: String)] {
        await loadIfNeeded()
        var sources = history.sleepSources
        if sources.isEmpty { sources = await source.sourceNames(for: .sleep) }
        return sources.map { (id: $0.id, name: $0.name) }
    }
}
