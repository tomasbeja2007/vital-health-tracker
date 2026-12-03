import Foundation
import VitalCore

/// Thin wrapper around VitalCore's engines. Every compute entry point is `@concurrent`, so the maths
/// runs off the main actor; inputs and outputs are Sendable value types.
nonisolated enum ScoreEngine {
    /// Bump when the scoring maths changes, to invalidate every cached score.
    static let version = 1
    /// Days of history handed to the engine (≥ 90 plus room for the 30-day baselines).
    static let historyWindow = 120

    @concurrent
    static func report(_ input: EngineInput, calendar: Calendar) async -> DailyReport {
        DailyEngine.report(input, calendar: calendar)
    }

    @concurrent
    static func trends(endingOn day: Date, scores: [DailyScores], history: HealthHistory,
                       profile: ProfileInputs, calendar: Calendar) async -> TrendsReport {
        let first = DayMath.adding(days: -(historyWindow - 1), to: day, calendar: calendar)
        return TrendsEngine.report(endingOn: day, scores: scores, days: history.days(from: first, through: day),
                                   nights: history.nights(from: first, through: day), profile: profile, calendar: calendar)
    }

    /// Engine input for one day. Only history up to and including `day` is visible to the engine.
    static func input(for day: Date, history: HealthHistory, heart: [HeartSample], previousDayEffort: Int?,
                      recentRecovery: [Date: Int], profile: ProfileInputs, now: Date, calendar: Calendar) -> EngineInput {
        let first = DayMath.adding(days: -(historyWindow - 1), to: day, calendar: calendar)
        return EngineInput(
            day: day,
            days: history.days(from: first, through: day),
            nights: history.nights(from: first, through: day),
            heartSamples: heart,
            workouts: history.workouts(on: day, calendar: calendar),
            previousDayEffort: previousDayEffort,
            recentRecovery: recentRecovery,
            profile: profile,
            now: now
        )
    }

    /// Scores for several days, oldest first, threading yesterday's Effort and recent Recovery forward.
    @concurrent
    static func scores(for days: [Date], history: HealthHistory, heart: [Date: [HeartSample]], known: [Date: DailyScores],
                       profile: ProfileInputs, now: Date, calendar: Calendar) async -> [DailyScores] {
        var running = known
        var results: [DailyScores] = []
        for day in days.sorted() {
            let yesterday = DayMath.adding(days: -1, to: day, calendar: calendar)
            let windowStart = DayMath.adding(days: -30, to: day, calendar: calendar)
            var recent: [Date: Int] = [:]
            for (date, value) in running where date >= windowStart && date < day {
                if let recovery = value.recovery { recent[date] = recovery }
            }
            let engineInput = Self.input(for: day, history: history, heart: heart[day] ?? [],
                              previousDayEffort: running[yesterday]?.effort, recentRecovery: recent,
                              profile: profile, now: now, calendar: calendar)
            let dayScores = DailyEngine.report(engineInput, calendar: calendar).scores
            running[day] = dayScores
            results.append(dayScores)
        }
        return results
    }

    /// Deterministic fingerprint of everything a day's scores depend on (Hasher is seeded per launch,
    /// so it cannot be used for persisted keys). FNV-1a over a compact text form.
    static func inputHash(for day: Date, history: HealthHistory, profile: ProfileInputs, calendar: Calendar) -> String {
        let first = DayMath.adding(days: -30, to: day, calendar: calendar)
        var text = "v\(version)|\(day.timeIntervalSince1970)|\(profile.birthYear ?? 0)|\(profile.sleepNeedOverride ?? 0)|\(profile.preferredSleepSourceID ?? "")"
        for summary in history.days(from: first, through: day) {
            let values: [Double?] = [summary.steps, summary.activeEnergy, summary.exerciseMinutes, summary.restingHeartRate,
                                     summary.hrv?.value, summary.respiratoryRate, summary.bloodOxygen,
                                     summary.wristTemperature, summary.vo2Max, summary.maxHeartRate]
            text += "|d\(summary.day.timeIntervalSince1970):" + values.map { $0.map { String(format: "%.2f", $0) } ?? "-" }.joined(separator: ",")
            text += summary.hrv?.sourceID ?? ""
        }
        for night in history.nights(from: first, through: day) {
            text += "|n\(night.bedtime.timeIntervalSince1970)-\(night.wakeTime.timeIntervalSince1970)-\(night.segments.count)-\(Int(night.asleepMinutes))-\(night.sourceID)"
        }
        for workout in history.workouts(on: day, calendar: calendar) {
            text += "|w\(workout.id)"
        }
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return String(hash, radix: 16)
    }
}
