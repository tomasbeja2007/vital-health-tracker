import SwiftUI
import VitalCore

/// The status word shown beside a metric. Always rendered as a word next to its colour.
enum VitalsStatus: Hashable {
    case optimal, good, fair, low
    case inRange, above, below
    case thriving, steady, lowBand
    case logged

    var key: LocalizedStringKey {
        switch self {
        case .optimal: "Optimal"
        case .good: "Good"
        case .fair: "Fair"
        case .low: "Low"
        case .inRange: "In range"
        case .above: "Above"
        case .below: "Below"
        case .thriving: "Thriving"
        case .steady: "Steady"
        case .lowBand: "Low"
        case .logged: "Logged"
        }
    }

    var text: String {
        switch self {
        case .optimal: String(localized: "Optimal")
        case .good: String(localized: "Good")
        case .fair: String(localized: "Fair")
        case .low, .lowBand: String(localized: "Low")
        case .inRange: String(localized: "In range")
        case .above: String(localized: "Above")
        case .below: String(localized: "Below")
        case .thriving: String(localized: "Thriving")
        case .steady: String(localized: "Steady")
        case .logged: String(localized: "Logged")
        }
    }

    /// Picks the status for a display value.
    /// - Parameters:
    ///   - baseline: personal baseline in display units (z-scored metrics use it).
    ///   - usual: the range the value is compared with (Effort: suggested range).
    ///   - within: the Health Monitor's verdict, when it has one (keeps both screens in agreement).
    static func evaluate(_ kind: MetricKind, value: Double, baseline: Baseline?,
                         usual: ClosedRange<Double>?, within: Bool? = nil) -> VitalsStatus {
        switch kind {
        case .recovery:
            return band(Band(score: Int(value.rounded())))
        case .sleep:
            return quality(value)
        case .hrv, .vo2Max:
            guard let baseline else { return rangeStatus(value, usual: usual, median: nil, within: within) }
            return zStatus(baseline.z(value))
        case .cycleDay:
            return .logged
        case .effort, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .weight:
            return rangeStatus(value, usual: usual, median: baseline?.median, within: within)
        }
    }

    static func band(_ band: Band) -> VitalsStatus {
        switch band {
        case .thriving: .thriving
        case .steady: .steady
        case .low: .lowBand
        }
    }

    private static func quality(_ score: Double) -> VitalsStatus {
        switch score {
        case 85...: .optimal
        case 70..<85: .good
        case 50..<70: .fair
        default: .low
        }
    }

    private static func zStatus(_ z: Double) -> VitalsStatus {
        switch z {
        case 1...: .optimal
        case -1..<1: .good
        case -2 ..< -1: .fair
        default: .low
        }
    }

    private static func rangeStatus(_ value: Double, usual: ClosedRange<Double>?, median: Double?, within: Bool?) -> VitalsStatus {
        if within == true { return .inRange }
        if within == nil, let usual, usual.contains(value) { return .inRange }
        let centre = median ?? usual.map { ($0.lowerBound + $0.upperBound) / 2 } ?? value
        if within == nil, usual == nil { return .inRange }
        return value >= centre ? .above : .below
    }
}
