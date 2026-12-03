import Foundation
import VitalCore

/// Everything fetched for a contiguous range of local days, already mapped into VitalCore values.
/// A cache only: rebuilt from Apple Health on every refresh, never stored.
nonisolated struct HealthHistory: Sendable {
    /// First and last local day covered (start of day, inclusive). `start > end` means empty.
    var start: Date
    var end: Date
    var days: [DaySummary]
    var nights: [NightSleep]
    var workouts: [WorkoutSummary]
    var sleepSources: [HealthSource]

    static func empty(at day: Date) -> HealthHistory {
        HealthHistory(start: day, end: .distantPast, days: [], nights: [], workouts: [], sleepSources: [])
    }

    var isEmpty: Bool { start > end }

    func covers(_ day: Date) -> Bool { !isEmpty && day >= start && day <= end }

    /// True when Health returned anything worth scoring.
    var hasAnyData: Bool {
        !nights.isEmpty || days.contains { $0.steps != nil || $0.hrv != nil || $0.restingHeartRate != nil }
    }

    func summary(for day: Date) -> DaySummary? { days.first { $0.day == day } }

    func night(for day: Date) -> NightSleep? { nights.first { $0.wakeDay == day } }

    func workouts(on day: Date, calendar: Calendar) -> [WorkoutSummary] {
        workouts.filter { calendar.isDate($0.start, inSameDayAs: day) }
    }

    func days(from first: Date, through last: Date) -> [DaySummary] {
        days.filter { $0.day >= first && $0.day <= last }
    }

    func nights(from first: Date, through last: Date) -> [NightSleep] {
        nights.filter { $0.wakeDay >= first && $0.wakeDay <= last }
    }

    /// Combines two ranges; values from `newer` win for days both cover.
    func merged(with newer: HealthHistory) -> HealthHistory {
        guard !isEmpty else { return newer }
        guard !newer.isEmpty else { return self }
        var dayMap = Dictionary(days.map { ($0.day, $0) }, uniquingKeysWith: { _, b in b })
        for summary in newer.days { dayMap[summary.day] = summary }
        var nightMap = Dictionary(nights.map { ($0.wakeDay, $0) }, uniquingKeysWith: { _, b in b })
        for night in newer.nights { nightMap[night.wakeDay] = night }
        var workoutMap = Dictionary(workouts.map { ($0.id, $0) }, uniquingKeysWith: { _, b in b })
        for workout in newer.workouts { workoutMap[workout.id] = workout }
        let sources = sleepSources + newer.sleepSources.filter { !sleepSources.contains($0) }
        return HealthHistory(
            start: min(start, newer.start), end: max(end, newer.end),
            days: dayMap.values.sorted { $0.day < $1.day },
            nights: nightMap.values.sorted { $0.wakeDay < $1.wakeDay },
            workouts: workoutMap.values.sorted { $0.start < $1.start },
            sleepSources: sources
        )
    }
}

/// Fetches one range of history from a data source. Nonisolated: runs off the UI's data structures.
nonisolated enum HistoryLoader {
    static func load(source: any HealthDataSource, from first: Date, through last: Date,
                     preferredSleepSourceID: String?, calendar: Calendar) async throws -> HealthHistory {
        let start = calendar.startOfDay(for: first)
        let lastDay = calendar.startOfDay(for: last)
        let end = DayMath.adding(days: 1, to: lastDay, calendar: calendar)
        let sleepStart = DayMath.nightWindow(forWakeDay: start, calendar: calendar).start
        let sleepEnd = DayMath.nightWindow(forWakeDay: lastDay, calendar: calendar).end

        async let summaries = source.daySummaries(from: start, to: end)
        async let samples = source.sleepSamples(from: sleepStart, to: sleepEnd)
        async let workouts = source.workouts(from: start, to: end)
        let (days, sleep, sessions) = try await (summaries, samples, workouts)

        let nights = SleepAssembler.nights(from: sleep, preferredSourceID: preferredSleepSourceID, calendar: calendar)
            .filter { $0.wakeDay >= start && $0.wakeDay <= lastDay }
        var sources: [HealthSource] = []
        for sample in sleep where !sources.contains(where: { $0.id == sample.sourceID }) {
            sources.append(HealthSource(id: sample.sourceID, name: sample.sourceName))
        }
        return HealthHistory(start: start, end: lastDay, days: days.sorted { $0.day < $1.day },
                             nights: nights, workouts: sessions, sleepSources: sources)
    }
}
