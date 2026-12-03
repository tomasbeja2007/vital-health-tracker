import Foundation
import VitalCore

extension HealthRepository {
    /// Shows the real HealthKit sheet (no-op in demo mode), then reloads.
    func requestAuthorization() async {
        guard !isDemoMode else { return }
        try? await source.requestAuthorization()
        authorizationRequested = true
        UserDefaults.standard.set(true, forKey: AppSettings.Keys.healthRequested)
        invalidateAll()
        await refresh()
    }

    /// Asks HealthKit whether the sheet was already shown (read status itself is unknowable).
    func checkAuthorizationStatus() async {
        guard !isDemoMode, source.isAvailable else { return }
        let should = await source.shouldRequestAuthorization()
        if !should, !authorizationRequested {
            authorizationRequested = true
            UserDefaults.standard.set(true, forKey: AppSettings.Keys.healthRequested)
        }
    }

    /// Re-queries the recent window, rescores, writes the widget snapshot. Concurrent calls share one run.
    func refresh() async {
        if let loadTask {
            await loadTask.value
            return
        }
        let task = Task { await self.performRefresh() }
        loadTask = task
        await task.value
        loadTask = nil
    }

    func enableDemoMode(_ on: Bool) async {
        guard on != isDemoMode else { return }
        isDemoMode = on
        UserDefaults.standard.set(on, forKey: AppSettings.Keys.demoMode)
        source = on ? DemoHealthDataSource(endDay: today, calendar: calendar) : HealthKitDataSource()
        demoKey = nil
        history = .empty(at: today)
        hasAnyData = false
        invalidateAll()
        await refresh()
    }

    /// Profile inputs changed (birth year, sleep need, preferred source): rescore everything.
    func profileDidChange() {
        history = .empty(at: today)
        invalidateAll()
        Task { await self.refresh() }
    }

    func loadIfNeeded() async {
        if !hasLoadedOnce { await refresh() }
    }

    func invalidateAll() {
        reports = [:]
        trendsCache = [:]
        scores = [:]
        scoreHashes = [:]
        heartCache = [:]
        sourceNameCache = [:]
        lifetime = nil
    }

    private func performRefresh() async {
        isLoading = true
        defer { isLoading = false }
        let today = self.today
        rollDayIfNeeded(to: today)
        if isDemoMode { await rebuildDemoSourceIfNeeded(today: today) }
        let first = DayMath.adding(days: -(Self.historyDays - 1), to: today, calendar: calendar)
        do {
            let fresh = try await HistoryLoader.load(source: source, from: first, through: today,
                                                     preferredSleepSourceID: profile.preferredSleepSourceID, calendar: calendar)
            history = history.merged(with: fresh)
            isHealthLocked = false
        } catch HealthDataError.locked {
            isHealthLocked = true
        } catch {
            // No data or no permission look the same; keep whatever is cached.
        }
        hasAnyData = history.hasAnyData
        hasLoadedOnce = true
        reports = [:]
        trendsCache = [:]
        heartCache[today] = nil
        await ensureScores(from: DayMath.adding(days: -29, to: today, calendar: calendar), through: today)
        let report = await computeReport(for: today)
        reports[today] = report
        if hasAnyData {
            _ = evaluateMilestones()
            writeSnapshot(report)
            onRefresh?(report)
        }
        lastUpdated = Date.now
    }

    /// Extends the history backwards so `day` (and its 30-day baseline window) is covered.
    func ensureHistory(covering day: Date) async {
        let needed = DayMath.adding(days: -30, to: calendar.startOfDay(for: day), calendar: calendar)
        guard !history.isEmpty, needed < history.start else { return }
        let last = DayMath.adding(days: -1, to: history.start, calendar: calendar)
        guard let older = try? await HistoryLoader.load(source: source, from: needed, through: last,
                                                        preferredSleepSourceID: profile.preferredSleepSourceID,
                                                        calendar: calendar) else { return }
        history = older.merged(with: history)
    }

    /// Demo data is regenerated per day; with a requested band it picks the first seed whose today matches.
    private func rebuildDemoSourceIfNeeded(today: Date) async {
        let band = demoBand ?? settings.forcedBand
        let cutoff: Date? = settings.forcedTimeOfDay == nil ? nil : now
        let key = "\(today.timeIntervalSince1970)|\(band?.rawValue ?? "-")|\(cutoff?.timeIntervalSince1970 ?? 0)"
        guard key != demoKey else { return }
        demoKey = key
        history = .empty(at: today)
        invalidateAll()
        source = await DemoSeedPicker.source(matching: band, today: today, cutoff: cutoff, profile: profile,
                                             now: now, calendar: calendar)
    }

    private func rollDayIfNeeded(to today: Date) {
        guard today != currentDay else { return }
        let old = currentDay
        currentDay = today
        invalidateAll()
        onDayChange?(old, today)
    }
}

/// Finds demo data whose today lands in a requested Recovery band (previews, `-VitalRecoveryBand`).
nonisolated enum DemoSeedPicker {
    @concurrent
    static func source(matching band: Band?, today: Date, cutoff: Date?, profile: ProfileInputs,
                       now: Date, calendar: Calendar) async -> DemoHealthDataSource {
        let standard = DemoHealthDataSource(seed: 42, endDay: today, cutoff: cutoff, calendar: calendar)
        guard let band else { return standard }
        let first = DayMath.adding(days: -(ScoreEngine.historyWindow - 1), to: today, calendar: calendar)
        let end = DayMath.adding(days: 1, to: today, calendar: calendar)
        for seed in UInt64(42)...UInt64(53) {
            let candidate = DemoHealthDataSource(seed: seed, endDay: today, cutoff: cutoff, calendar: calendar)
            guard let history = try? await HistoryLoader.load(source: candidate, from: first, through: today,
                                                              preferredSleepSourceID: nil, calendar: calendar),
                  let heart = try? await candidate.heartSamples(from: today, to: end) else { continue }
            let input = ScoreEngine.input(for: today, history: history, heart: heart, previousDayEffort: nil,
                                          recentRecovery: [:], profile: profile, now: now, calendar: calendar)
            if DailyEngine.report(input, calendar: calendar).recovery?.band == band { return candidate }
        }
        return standard
    }
}
