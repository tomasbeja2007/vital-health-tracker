import Foundation
import VitalCore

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
