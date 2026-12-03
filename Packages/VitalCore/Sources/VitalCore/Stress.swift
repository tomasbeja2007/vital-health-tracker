import Foundation

public enum StressLevel: String, Sendable, Codable, CaseIterable, Hashable {
    case calm, balanced, elevated, high
}

public struct StressReading: Sendable, Hashable {
    public var hourStart: Date
    public var level: StressLevel

    public init(hourStart: Date, level: StressLevel) {
        self.hourStart = hourStart
        self.level = level
    }
}

public struct StressResult: Sendable, Hashable {
    public var readings: [StressReading]
    public var current: StressLevel
    public var lastReading: Date

    public init(readings: [StressReading], current: StressLevel, lastReading: Date) {
        self.readings = readings
        self.current = current
        self.lastReading = lastReading
    }
}

/// Daytime (07:00–22:59) heart rate, outside workouts and their 15-minute cool-down, bucketed hourly and
/// compared with resting HR. Nil when there is no daytime heart-rate data (the tile is hidden).
public enum StressScorer {
    public static let daytimeHours = 7..<23
    static let cooldownMinutes = 15

    public static func evaluate(heartSamples: [HeartSample], restingHR: Double?, workouts: [WorkoutSummary], calendar: Calendar) -> StressResult? {
        let excluded = workouts.map { workout in
            (start: workout.start, end: calendar.date(byAdding: .minute, value: cooldownMinutes, to: workout.end) ?? workout.end)
        }
        let daytime = heartSamples.filter { sample in
            guard sample.bpm.isFinite, sample.bpm >= 30, sample.bpm <= 220 else { return false }
            guard daytimeHours.contains(calendar.component(.hour, from: sample.date)) else { return false }
            return !excluded.contains { sample.date >= $0.start && sample.date <= $0.end }
        }
        guard !daytime.isEmpty else { return nil }

        let resting: Double
        if let restingHR, restingHR.isFinite, restingHR > 0 {
            resting = restingHR
        } else {
            resting = Stats.percentile(daytime.map { $0.bpm }, 0.1) ?? 60
        }

        var buckets: [Date: [Double]] = [:]
        for sample in daytime {
            let hour = calendar.dateInterval(of: .hour, for: sample.date)?.start ?? sample.date
            buckets[hour, default: []].append(sample.bpm)
        }
        let readings: [StressReading] = buckets.keys.sorted().compactMap { hour in
            guard let average = Stats.mean(buckets[hour] ?? []) else { return nil }
            return StressReading(hourStart: hour, level: level(average: average, resting: resting))
        }
        guard let last = readings.last, let lastSample = daytime.map({ $0.date }).max() else { return nil }
        return StressResult(readings: readings, current: last.level, lastReading: lastSample)
    }

    /// Hourly average vs resting HR: < +25 % calm, < +40 % balanced, < +55 % elevated, else high.
    public static func level(average: Double, resting: Double) -> StressLevel {
        guard resting > 0 else { return .balanced }
        let lift = (average - resting) / resting
        switch lift {
        case ..<0.25: return .calm
        case ..<0.40: return .balanced
        case ..<0.55: return .elevated
        default: return .high
        }
    }
}
