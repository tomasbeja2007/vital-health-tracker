import Foundation

/// Vitality 0–100: weighted average of 30-day Sleep (30 %), Recovery (30 %), steps vs 8,000 (20 %)
/// and a VO₂ max percentile estimate (20 %), re-weighted when something is missing.
public enum VitalityScorer {
    public static let stepsTarget = 8000.0

    public static func score(sleepScores: [Int], recoveryScores: [Int], dailySteps: [Double], vo2Max: Double?, age: Int?) -> Int? {
        var weighted = 0.0
        var totalWeight = 0.0
        if let sleep = Stats.mean(sleepScores.map { Double($0) }) {
            weighted += 0.3 * sleep
            totalWeight += 0.3
        }
        if let recovery = Stats.mean(recoveryScores.map { Double($0) }) {
            weighted += 0.3 * recovery
            totalWeight += 0.3
        }
        if let steps = Stats.mean(dailySteps.filter { $0 >= 0 }) {
            weighted += 0.2 * min(100, steps / stepsTarget * 100)
            totalWeight += 0.2
        }
        if let vo2 = vo2Max, vo2.isFinite, vo2 > 0 {
            weighted += 0.2 * vo2Percentile(vo2, age: age)
            totalWeight += 0.2
        }
        guard totalWeight > 0 else { return nil }
        return Int(Stats.clamp((weighted / totalWeight).rounded(), 0...100))
    }

    /// Rough population percentile (0–100) of a VO₂ max for an age, without sex: a logistic around an
    /// age-adjusted reference. Not a clinical figure.
    public static func vo2Percentile(_ vo2: Double, age: Int?) -> Double {
        let reference: Double
        if let age {
            reference = 44 - 0.32 * Double(max(0, age - 25))
        } else {
            reference = 40
        }
        return 100 / (1 + exp(-(vo2 - reference) / 4))
    }
}
