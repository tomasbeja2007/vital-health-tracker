import Foundation
import VitalCore

extension HealthRepository {
    /// Full report for one day (heart samples + workouts included). Uses cached scores for context.
    func computeReport(for day: Date) async -> DailyReport {
        let yesterday = DayMath.adding(days: -1, to: day, calendar: calendar)
        await ensureHistory(covering: day)
        await ensureScores(from: DayMath.adding(days: -7, to: day, calendar: calendar), through: yesterday)
        let heart = await heartSamples(for: [day])[day] ?? []
        let input = ScoreEngine.input(for: day, history: history, heart: heart,
                                      previousDayEffort: scores[yesterday]?.effort,
                                      recentRecovery: recentRecovery(before: day), profile: profile,
                                      now: now, calendar: calendar)
        let report = await ScoreEngine.report(input, calendar: calendar)
        scores[day] = report.scores
        scoreHashes[day] = ScoreEngine.inputHash(for: day, history: history, profile: profile, calendar: calendar)
        return report
    }

    /// Makes sure `scores` holds every day in the range: memory → SwiftData (hash-checked) → compute.
    func ensureScores(from first: Date, through last: Date) async {
        await ensureHistory(covering: first)
        let currentToday = today
        var missing: [Date: String] = [:]
        for day in DayMath.days(from: first, to: min(last, currentToday), calendar: calendar) {
            let hash = ScoreEngine.inputHash(for: day, history: history, profile: profile, calendar: calendar)
            if scoreHashes[day] == hash, scores[day] != nil { continue }
            if !isDemoMode, day != currentToday, let cached = persistence.cachedScores(for: day, hash: hash) {
                scores[day] = cached
                scoreHashes[day] = hash
                continue
            }
            missing[day] = hash
        }
        guard !missing.isEmpty else { return }
        let days = missing.keys.sorted()
        let heart = await heartSamples(for: days)
        let computed = await ScoreEngine.scores(for: days, history: history, heart: heart, known: scores,
                                                profile: profile, now: now, calendar: calendar)
        for result in computed {
            scores[result.day] = result
            guard let hash = missing[result.day] else { continue }
            scoreHashes[result.day] = hash
            if !isDemoMode, result.day != currentToday { persistence.store(result, hash: hash) }
        }
        persistence.save()
    }

    /// Raw heart-rate samples for whole days (zones + stress), fetched in runs of up to 7 days.
    func heartSamples(for days: [Date]) async -> [Date: [HeartSample]] {
        var result: [Date: [HeartSample]] = [:]
        var toFetch: [Date] = []
        for day in days {
            if let cached = heartCache[day] { result[day] = cached } else { toFetch.append(day) }
        }
        for run in Self.runs(of: toFetch.sorted(), maxLength: 7, calendar: calendar) {
            guard let first = run.first, let last = run.last else { continue }
            let end = DayMath.adding(days: 1, to: last, calendar: calendar)
            let samples = (try? await source.heartSamples(from: first, to: end)) ?? []
            let grouped = Dictionary(grouping: samples) { calendar.startOfDay(for: $0.date) }
            for day in run {
                let daySamples = grouped[day] ?? []
                result[day] = daySamples
                if day != today { heartCache[day] = daySamples }
            }
        }
        return result
    }

    /// Recovery scores known for the 30 days before `day`.
    func recentRecovery(before day: Date) -> [Date: Int] {
        let start = DayMath.adding(days: -30, to: day, calendar: calendar)
        var result: [Date: Int] = [:]
        for (date, value) in scores where date >= start && date < day {
            if let recovery = value.recovery { result[date] = recovery }
        }
        return result
    }

    /// Splits sorted days into runs of consecutive days, each at most `maxLength` long.
    static func runs(of days: [Date], maxLength: Int, calendar: Calendar) -> [[Date]] {
        var runs: [[Date]] = []
        for day in days {
            if var current = runs.last, let previous = current.last, current.count < maxLength,
               DayMath.dayCount(from: previous, to: day, calendar: calendar) == 1 {
                current.append(day)
                runs[runs.count - 1] = current
            } else {
                runs.append([day])
            }
        }
        return runs
    }
}
