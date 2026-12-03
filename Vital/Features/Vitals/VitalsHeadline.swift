import Foundation
import VitalCore

/// The serif data headline at the top of the Vitals tab, built from the day's own numbers.
enum VitalsHeadline {
    static func make(monitor: HealthMonitorResult, steps: VitalsReading?) -> String {
        guard monitor.total > 0 else {
            return String(localized: "Your vitals appear here once a watch or ring syncs a night of data.")
        }
        let outside = monitor.items.filter { !$0.isWithin }
        switch outside.count {
        case 0:
            return allWithin(steps: steps)
        case 1:
            let name = VitalsCatalog.inlineName(outside[0].metric)
            if outside[0].consecutiveOutsideDays >= 3 {
                return String(localized: "\(name.vitalsCapitalizedFirst) has been outside your usual range for \(outside[0].consecutiveOutsideDays) days. If this continues, consider checking in with a doctor.")
            }
            return String(localized: "\(name.vitalsCapitalizedFirst) sits outside your usual range; everything else is where it usually is.")
        default:
            return String(localized: "\(outside.count) of \(monitor.total) vitals sit outside your usual range. One night like this is common.")
        }
    }

    private static func allWithin(steps: VitalsReading?) -> String {
        switch steps?.status {
        case .above?:
            return String(localized: "Everything sits in your usual range, and steps are well above it.")
        case .below?:
            return String(localized: "Everything sits in your usual range, while steps are below your usual so far.")
        default:
            return String(localized: "Everything sits in your usual range today.")
        }
    }
}

/// One-line hints for metrics with nothing to show on the selected day.
enum VitalsMissingHint {
    static func text(_ kind: MetricKind, report: DailyReport, baseline: Baseline?, units: VitalsUnits) -> String {
        switch kind {
        case .recovery, .sleep:
            if case .calibrating(let remaining) = report.calibration {
                let name = VitalsCatalog.name(kind)
                return String(localized: "\(name) appears after \(remaining) more nights of sleep data.")
            }
            if report.nightPending {
                return String(localized: "Arrives once last night's sleep syncs from your watch or ring.")
            }
            return VitalsCatalog.deviceHint(kind)
        case .effort, .cycleDay:
            return VitalsCatalog.deviceHint(kind)
        case .hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .vo2Max, .weight:
            guard let baseline, kind != .wristTemperature else {
                return baseline == nil ? VitalsCatalog.deviceHint(kind)
                    : String(localized: "No reading for this night yet. It usually syncs after your watch charges.")
            }
            let scale = units.scale(for: kind, reference: baseline.median)
            let usual = units.formatWithUnit(scale.apply(baseline.median), kind)
            return String(localized: "No reading for this day yet. Your usual is \(usual).")
        }
    }
}

extension String {
    /// "your HRV" → "Your HRV" (only the first character changes).
    fileprivate var vitalsCapitalizedFirst: String {
        guard let first else { return self }
        return first.uppercased() + dropFirst()
    }
}
