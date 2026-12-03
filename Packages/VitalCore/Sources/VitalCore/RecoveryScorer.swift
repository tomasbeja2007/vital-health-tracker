import Foundation

public struct RecoveryContributor: Sendable, Hashable {
    public var metric: MetricKind
    public var value: Double
    /// The baseline the value was compared with (nil for the sleep score, which is already 0–100).
    public var baseline: Baseline?
    /// Robust z-score of the value against its baseline (clamped to ±3), in the metric's own direction.
    /// For `.sleep` it is the score rescaled to −2…2.
    public var z: Double

    public init(metric: MetricKind, value: Double, baseline: Baseline?, z: Double) {
        self.metric = metric
        self.value = value
        self.baseline = baseline
        self.z = z
    }
}

public struct RecoveryResult: Sendable, Hashable {
    public var score: Int
    public var band: Band
    public var contributors: [RecoveryContributor]

    public init(score: Int, band: Band, contributors: [RecoveryContributor]) {
        self.score = score
        self.band = band
        self.contributors = contributors
    }
}

/// Recovery 0–100 from robust z-scores against the personal baseline:
/// HRV +0.45 (same-source baseline only), resting HR −0.25, sleep score (−2…2) +0.20,
/// respiratory rate −|z| ×0.10. Missing inputs are re-weighted; a logistic maps the result so an
/// exactly-at-baseline day lands on 58.
public enum RecoveryScorer {
    public static let hrvWeight = 0.45
    public static let restingHRWeight = 0.25
    public static let sleepWeight = 0.20
    public static let respiratoryWeight = 0.10
    public static let atBaselineScore = 58.0
    /// Fewest history values a baseline needs before it may contribute.
    public static let minimumHistory = 3
    static let steepness = 1.1
    static let offset = log(58.0 / 42.0)

    public static func score(hrv: SourcedValue?, hrvHistory: [SourcedValue], restingHR: Double?, restingHRHistory: [Double],
                             sleepScore: Int?, respiratoryRate: Double?, respiratoryHistory: [Double]) -> RecoveryResult? {
        var contributors: [RecoveryContributor] = []
        var weighted = 0.0
        var totalWeight = 0.0
        var hasHeartInput = false

        if let hrv, hrv.value.isFinite,
           let baseline = makeBaseline(hrvHistory.filter { $0.sourceID == hrv.sourceID }.map { $0.value }) {
            let z = baseline.z(hrv.value)
            contributors.append(RecoveryContributor(metric: .hrv, value: hrv.value, baseline: baseline, z: z))
            weighted += hrvWeight * z
            totalWeight += hrvWeight
            hasHeartInput = true
        }
        if let restingHR, restingHR.isFinite, let baseline = makeBaseline(restingHRHistory) {
            let z = baseline.z(restingHR)
            contributors.append(RecoveryContributor(metric: .restingHeartRate, value: restingHR, baseline: baseline, z: z))
            weighted += restingHRWeight * -z
            totalWeight += restingHRWeight
            hasHeartInput = true
        }
        guard hasHeartInput else { return nil }

        if let sleepScore {
            let z = Stats.clamp((Double(sleepScore) - 50) / 25, -2...2)
            contributors.append(RecoveryContributor(metric: .sleep, value: Double(sleepScore), baseline: nil, z: z))
            weighted += sleepWeight * z
            totalWeight += sleepWeight
        }
        if let respiratoryRate, respiratoryRate.isFinite, let baseline = makeBaseline(respiratoryHistory) {
            let z = baseline.z(respiratoryRate)
            contributors.append(RecoveryContributor(metric: .respiratoryRate, value: respiratoryRate, baseline: baseline, z: z))
            weighted += respiratoryWeight * -abs(z)
            totalWeight += respiratoryWeight
        }

        let combined = weighted / totalWeight
        let score = mapToScore(combined)
        return RecoveryResult(score: score, band: Band(score: score), contributors: contributors)
    }

    /// Logistic map of the combined z (≈ −3…3) to 0–100. combined = 0 → 58.
    public static func mapToScore(_ combined: Double) -> Int {
        guard combined.isFinite else { return Int(atBaselineScore) }
        let probability = 1 / (1 + exp(-(steepness * combined + offset)))
        return Int(Stats.clamp((probability * 100).rounded(), 0...100))
    }

    static func makeBaseline(_ values: [Double]) -> Baseline? {
        let finite = values.filter { $0.isFinite }
        guard finite.count >= minimumHistory else { return nil }
        return Baseline(values: finite)
    }
}
