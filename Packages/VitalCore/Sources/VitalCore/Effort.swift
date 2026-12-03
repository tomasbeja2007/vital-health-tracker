import Foundation

/// Heart-rate zones from heart-rate reserve: Z1 50–60 % … Z5 90–100 %.
public struct HeartRateZones: Sendable, Hashable {
    public var resting: Double
    public var max: Double

    public init(resting: Double, max: Double) {
        self.resting = resting
        self.max = max
    }

    /// Heart-rate reserve (max − resting), never negative.
    public var reserve: Double { Swift.max(0, self.max - resting) }

    /// Zone 1…5, or nil below 50 % of reserve.
    public func zone(for bpm: Double) -> Int? {
        let hrr = reserve
        guard hrr > 0, bpm.isFinite else { return nil }
        let fraction = (bpm - resting) / hrr
        switch fraction {
        case ..<0.5: return nil
        case ..<0.6: return 1
        case ..<0.7: return 2
        case ..<0.8: return 3
        case ..<0.9: return 4
        default: return 5
        }
    }

    /// Whole-bpm bounds of a zone (1…5), non-overlapping.
    public func bounds(_ zone: Int) -> ClosedRange<Int> {
        let z = Swift.min(Swift.max(zone, 1), 5)
        let lowerFraction = 0.4 + 0.1 * Double(z)
        let lower = Int((resting + reserve * lowerFraction).rounded())
        if z == 5 {
            return lower...Swift.max(lower, Int(self.max.rounded()))
        }
        let nextLower = Int((resting + reserve * (lowerFraction + 0.1)).rounded())
        return lower...Swift.max(lower, nextLower - 1)
    }
}

public enum MaxHeartRate {
    /// Days of observed maxima needed before they are trusted.
    public static let minimumDays = 10

    /// Robust high percentile (95th) of reliable daily maxima (≥ 10 days), else 208 − 0.7 × age, else 190.
    public static func estimate(observedDailyMaxima: [Double], age: Int?) -> Double {
        let reliable = observedDailyMaxima.filter { $0.isFinite && $0 >= 100 && $0 <= 230 }
        if reliable.count >= minimumDays, let high = Stats.percentile(reliable, 0.95), high >= 140 {
            return high
        }
        if let age, (10...110).contains(age) {
            return 208 - 0.7 * Double(age)
        }
        return 190
    }
}

public struct EffortResult: Sendable, Hashable {
    /// 0–100 (shown as "62%").
    public var score: Int
    public var trimp: Double
    /// Minutes per zone, keys 1…5.
    public var zoneMinutes: [Int: Double]
    /// True when no heart-rate samples existed and the score comes from active energy.
    public var estimatedFromMovement: Bool

    public init(score: Int, trimp: Double, zoneMinutes: [Int: Double], estimatedFromMovement: Bool) {
        self.score = score
        self.trimp = trimp
        self.zoneMinutes = zoneMinutes
        self.estimatedFromMovement = estimatedFromMovement
    }
}

public struct WorkoutEffort: Sendable, Hashable, Identifiable {
    public var workout: WorkoutSummary
    /// The workout's own effort, 0–100.
    public var effort: Int
    public var id: String { workout.id }

    public init(workout: WorkoutSummary, effort: Int) {
        self.workout = workout
        self.effort = effort
    }
}

/// Effort 0–100 = 100 × (1 − e^(−TRIMP / 220)), TRIMP = Σ zone weight (1…5) × minutes in zone.
public enum EffortScorer {
    public static let trimpScale = 220.0
    /// A single heart-rate sample never stands for more than 5 minutes.
    public static let maximumSampleSeconds: TimeInterval = 300
    public static let lastSampleSeconds: TimeInterval = 60
    /// TRIMP credited for a movement-only day that matches the active-energy baseline.
    public static let movementTrimpAtBaseline = 130.0

    static var emptyZones: [Int: Double] { [1: 0, 2: 0, 3: 0, 4: 0, 5: 0] }

    public static func score(heartSamples: [HeartSample], zones: HeartRateZones) -> EffortResult {
        let samples = heartSamples
            .filter { $0.bpm.isFinite && $0.bpm >= 25 && $0.bpm <= 250 }
            .sorted { $0.date < $1.date }
        var minutes = emptyZones
        for (index, sample) in samples.enumerated() {
            let seconds: TimeInterval
            if index + 1 < samples.count {
                seconds = min(samples[index + 1].date.timeIntervalSince(sample.date), maximumSampleSeconds)
            } else {
                seconds = lastSampleSeconds
            }
            guard seconds > 0, let zone = zones.zone(for: sample.bpm) else { continue }
            minutes[zone, default: 0] += seconds / 60
        }
        let trimp = minutes.reduce(0.0) { $0 + Double($1.key) * $1.value }
        return EffortResult(score: effortScore(trimp: trimp), trimp: trimp, zoneMinutes: minutes, estimatedFromMovement: false)
    }

    /// Fallback without heart-rate samples: active energy relative to its 30-day baseline
    /// ("Estimated from movement").
    public static func scoreFromMovement(activeEnergy: Double?, baseline: Baseline?) -> EffortResult {
        guard let energy = activeEnergy, energy.isFinite, energy > 0 else {
            return EffortResult(score: 0, trimp: 0, zoneMinutes: emptyZones, estimatedFromMovement: true)
        }
        let reference = baseline.map { max($0.median, 50) } ?? 500
        let ratio = Stats.clamp(energy / reference, 0...4)
        let trimp = movementTrimpAtBaseline * ratio
        return EffortResult(score: effortScore(trimp: trimp), trimp: trimp, zoneMinutes: emptyZones, estimatedFromMovement: true)
    }

    public static func workoutEffort(_ workout: WorkoutSummary, heartSamples: [HeartSample], zones: HeartRateZones) -> WorkoutEffort {
        let inside = heartSamples.filter { $0.date >= workout.start && $0.date <= workout.end }
        if !inside.isEmpty {
            return WorkoutEffort(workout: workout, effort: score(heartSamples: inside, zones: zones).score)
        }
        if let average = workout.averageHeartRate, let zone = zones.zone(for: average) {
            return WorkoutEffort(workout: workout, effort: effortScore(trimp: Double(zone) * workout.minutes))
        }
        return WorkoutEffort(workout: workout, effort: 0)
    }

    /// Today's suggested Effort range for a Recovery band.
    public static func suggestedRange(for band: Band) -> ClosedRange<Int> {
        switch band {
        case .thriving: 60...85
        case .steady: 40...65
        case .low: 15...40
        }
    }

    public static func effortScore(trimp: Double) -> Int {
        guard trimp.isFinite, trimp > 0 else { return 0 }
        let value = 100 * (1 - exp(-trimp / trimpScale))
        return Int(Stats.clamp(value.rounded(), 0...100))
    }
}
