import Foundation
import VitalCore

/// A linear conversion from stored values (HealthKit units) to display units.
/// Wrist temperature uses `offset` = baseline median so the display value is a deviation.
struct VitalsScale: Equatable {
    var offset: Double = 0
    var factor: Double = 1

    func apply(_ value: Double) -> Double { (value - offset) * factor }

    func apply(_ baseline: Baseline) -> Baseline {
        Baseline(median: apply(baseline.median), mad: baseline.mad * abs(factor), count: baseline.count)
    }
}

/// Units chosen from Settings → Units (Auto follows the locale's measurement system).
struct VitalsUnits: Equatable {
    let imperial: Bool

    init(mode: UnitsMode, locale: Locale = .current) {
        switch mode {
        case .metric: imperial = false
        case .imperial: imperial = true
        case .auto: imperial = locale.measurementSystem == .us
        }
    }

    func unit(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery, .sleep, .effort, .bloodOxygen: "%"
        case .hrv: String(localized: "ms")
        case .restingHeartRate: String(localized: "bpm")
        case .respiratoryRate: String(localized: "br/min")
        case .wristTemperature: imperial ? "°F" : "°C"
        case .steps: String(localized: "steps")
        case .activeEnergy: String(localized: "kcal")
        case .exerciseMinutes: String(localized: "min")
        case .vo2Max: String(localized: "ml/kg/min")
        case .weight: imperial ? String(localized: "lb") : String(localized: "kg")
        case .cycleDay: String(localized: "day")
        }
    }

    func digits(_ kind: MetricKind) -> Int {
        switch kind {
        case .respiratoryRate, .wristTemperature, .vo2Max, .weight: 1
        case .recovery, .sleep, .effort, .hrv, .restingHeartRate, .bloodOxygen,
             .steps, .activeEnergy, .exerciseMinutes, .cycleDay: 0
        }
    }

    /// Conversion for `kind`. `reference` is the baseline median (needed for the temperature
    /// deviation) or, failing that, a sample value (used to detect fractional blood oxygen).
    func scale(for kind: MetricKind, reference: Double?) -> VitalsScale {
        switch kind {
        case .wristTemperature:
            return VitalsScale(offset: reference ?? 0, factor: imperial ? 1.8 : 1)
        case .weight:
            return VitalsScale(offset: 0, factor: imperial ? 2.204_62 : 1)
        case .bloodOxygen:
            let fractional = (reference ?? 100) <= 1.5
            return VitalsScale(offset: 0, factor: fractional ? 100 : 1)
        case .recovery, .sleep, .effort, .hrv, .restingHeartRate, .respiratoryRate,
             .steps, .activeEnergy, .exerciseMinutes, .vo2Max, .cycleDay:
            return VitalsScale()
        }
    }

    /// The wrist-temperature "usual" half-width (±0.5 °C) in display units.
    var temperatureTolerance: Double { imperial ? 0.9 : 0.5 }

    func format(_ value: Double, _ kind: MetricKind) -> String {
        switch kind {
        case .wristTemperature: VitalFormat.signed(value, digits: 1)
        default: VitalFormat.number(value, digits: digits(kind))
        }
    }

    /// "62 ms", "+0.1 °C", "84%".
    func formatWithUnit(_ value: Double, _ kind: MetricKind) -> String {
        let number = format(value, kind)
        let unitText = unit(kind)
        return unitText == "%" ? "\(number)%" : "\(number) \(unitText)"
    }

    /// "44–66", or "±0.5" for wrist temperature.
    func rangeText(_ range: ClosedRange<Double>, _ kind: MetricKind) -> String {
        if kind == .wristTemperature {
            return "±" + VitalFormat.number(range.upperBound, digits: 1)
        }
        return "\(format(range.lowerBound, kind))–\(format(range.upperBound, kind))"
    }
}
