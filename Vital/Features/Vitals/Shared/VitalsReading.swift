import SwiftUI
import VitalCore

/// One metric's value for a day, already converted to display units, with its personal range and status.
/// Shared by the Vitals cards, the Health Monitor rows and Metric detail so all three always agree.
struct VitalsReading {
    let kind: MetricKind
    let value: Double
    let baseline: Baseline?
    let usual: ClosedRange<Double>?
    let status: VitalsStatus
    let units: VitalsUnits
    let band: Band?

    /// - Parameters:
    ///   - raw: stored value (HealthKit units); scores are 0–100.
    ///   - rawBaseline: baseline in stored units (scores: from score history).
    ///   - suggested: Effort's suggested range (used as Effort's "usual").
    ///   - within: Health Monitor verdict for monitored vitals.
    init?(kind: MetricKind, raw: Double?, rawBaseline: Baseline?, units: VitalsUnits,
          suggested: ClosedRange<Int>? = nil, within: Bool? = nil) {
        guard let raw, raw.isFinite else { return nil }
        if kind == .wristTemperature, rawBaseline == nil { return nil }   // a deviation needs a baseline
        let scale = units.scale(for: kind, reference: rawBaseline?.median ?? raw)
        let value = scale.apply(raw)
        let baseline = rawBaseline.map { scale.apply($0) }
        let usual = Self.usualRange(kind, baseline: baseline, units: units, suggested: suggested)
        self.kind = kind
        self.value = value
        self.baseline = baseline
        self.usual = usual
        self.units = units
        self.band = kind == .recovery ? Band(score: Int(value.rounded())) : nil
        self.status = VitalsStatus.evaluate(kind, value: value, baseline: baseline, usual: usual, within: within)
    }

    var valueText: String { units.format(value, kind) }
    var unitText: String { units.unit(kind) }
    var tint: Color { VitalsCatalog.tint(kind, band: band) }
    var ink: Color { VitalsCatalog.ink(kind, band: band) }
    var name: String { VitalsCatalog.name(kind) }

    /// "Your range 44–66" style text, or nil while a range is still building.
    var rangeText: String? { usual.map { units.rangeText($0, kind) } }

    /// Slider track domain: the usual range with breathing room, always containing today's value.
    var domain: ClosedRange<Double> {
        if VitalsCatalog.isScore(kind) { return 0...100 }
        let usual = usual ?? (value...value)
        let width = max(usual.upperBound - usual.lowerBound, abs(value) * 0.1, 0.2)
        var lower = min(usual.lowerBound - width * 0.6, value - width * 0.15)
        var upper = max(usual.upperBound + width * 0.6, value + width * 0.15)
        if let limits = Self.limits(kind) {
            lower = max(lower, limits.lowerBound)
            upper = min(upper, limits.upperBound)
        }
        return upper > lower ? lower...upper : lower...(lower + 1)
    }

    /// The slider's personal range (a zero-width range at today's value while it builds).
    var sliderUsual: ClosedRange<Double> { usual ?? (value...value) }

    var minLabel: String {
        guard let usual else { return String(localized: "Range builds") }
        return units.format(usual.lowerBound, kind)
    }

    var maxLabel: String {
        guard let usual else { return "" }
        return units.format(usual.upperBound, kind)
    }

    var accessibilityText: String {
        let reading = units.formatWithUnit(value, kind)
        guard let rangeText else { return "\(name), \(reading), \(status.text)" }
        return String(localized: "\(name), \(reading), \(status.text). Your usual range \(rangeText).")
    }

    // MARK: - Ranges

    static func usualRange(_ kind: MetricKind, baseline: Baseline?, units: VitalsUnits,
                           suggested: ClosedRange<Int>?) -> ClosedRange<Double>? {
        if kind == .effort, let suggested {
            return Double(suggested.lowerBound)...Double(suggested.upperBound)
        }
        if kind == .wristTemperature {
            return -units.temperatureTolerance...units.temperatureTolerance
        }
        if kind == .cycleDay { return 1...28 }
        guard let range = baseline?.usualRange else { return nil }
        guard let limits = limits(kind) else { return range }
        let lower = max(range.lowerBound, limits.lowerBound)
        let upper = min(range.upperBound, limits.upperBound)
        return upper >= lower ? lower...upper : nil
    }

    /// Physical limits a range can never cross (nil = unbounded).
    static func limits(_ kind: MetricKind) -> ClosedRange<Double>? {
        switch kind {
        case .recovery, .sleep, .effort, .bloodOxygen: 0...100
        case .hrv, .restingHeartRate, .respiratoryRate, .steps, .activeEnergy,
             .exerciseMinutes, .vo2Max, .weight: 0...Double.greatestFiniteMagnitude
        case .cycleDay: 1...60
        case .wristTemperature: nil
        }
    }
}
