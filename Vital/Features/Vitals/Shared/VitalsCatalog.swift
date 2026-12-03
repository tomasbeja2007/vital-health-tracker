import SwiftUI
import VitalCore

/// Names, symbols and hints for every metric, as shown on the Vitals tab, Health Monitor and Metric detail.
enum VitalsCatalog {
    /// Full display name ("Heart rate variability").
    static func name(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: String(localized: "Recovery")
        case .sleep: String(localized: "Sleep")
        case .effort: String(localized: "Effort")
        case .hrv: String(localized: "Heart rate variability")
        case .restingHeartRate: String(localized: "Resting heart rate")
        case .respiratoryRate: String(localized: "Respiratory rate")
        case .bloodOxygen: String(localized: "Blood oxygen")
        case .wristTemperature: String(localized: "Wrist temperature")
        case .steps: String(localized: "Steps")
        case .activeEnergy: String(localized: "Active energy")
        case .exerciseMinutes: String(localized: "Exercise")
        case .vo2Max: String(localized: "VO₂ max")
        case .weight: String(localized: "Weight")
        case .cycleDay: String(localized: "Cycle day")
        }
    }

    /// Name used inside a sentence ("your resting heart rate").
    static func inlineName(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: String(localized: "your recovery")
        case .sleep: String(localized: "your sleep")
        case .effort: String(localized: "your effort")
        case .hrv: String(localized: "your HRV")
        case .restingHeartRate: String(localized: "your resting heart rate")
        case .respiratoryRate: String(localized: "your respiratory rate")
        case .bloodOxygen: String(localized: "your blood oxygen")
        case .wristTemperature: String(localized: "your wrist temperature")
        case .steps: String(localized: "your steps")
        case .activeEnergy: String(localized: "your active energy")
        case .exerciseMinutes: String(localized: "your exercise minutes")
        case .vo2Max: String(localized: "your VO₂ max")
        case .weight: String(localized: "your weight")
        case .cycleDay: String(localized: "your cycle day")
        }
    }

    /// Short tile label (Health Monitor grid). Rendered uppercase.
    static func shortLabel(_ kind: MetricKind) -> String {
        switch kind {
        case .hrv: String(localized: "HRV")
        case .restingHeartRate: String(localized: "RHR")
        case .respiratoryRate: String(localized: "Resp")
        case .bloodOxygen: String(localized: "SpO₂")
        case .wristTemperature: String(localized: "Temp")
        case .vo2Max: String(localized: "VO₂")
        case .recovery, .sleep, .effort, .steps, .activeEnergy, .exerciseMinutes, .weight, .cycleDay: name(kind)
        }
    }

    static func symbol(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: "leaf"
        case .sleep: "moon"
        case .effort: "flame"
        case .hrv: "waveform.path.ecg"
        case .restingHeartRate: "heart"
        case .respiratoryRate: "lungs"
        case .bloodOxygen: "drop"
        case .wristTemperature: "thermometer.medium"
        case .steps: "figure.walk"
        case .activeEnergy: "bolt"
        case .exerciseMinutes: "figure.run"
        case .vo2Max: "speedometer"
        case .weight: "scalemass"
        case .cycleDay: "calendar"
        }
    }

    /// One line on which device or app provides the metric (shown when it has never been seen).
    static func deviceHint(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: String(localized: "Recovery needs a night of sleep with heart rate from a watch or ring.")
        case .sleep: String(localized: "Sleep comes from a watch, ring or app that writes sleep to Apple Health.")
        case .effort: String(localized: "Effort builds from heart rate or movement during the day.")
        case .hrv: String(localized: "HRV comes from Apple Watch or a ring that syncs to Apple Health.")
        case .restingHeartRate: String(localized: "Resting heart rate comes from Apple Watch or a ring.")
        case .respiratoryRate: String(localized: "Respiratory rate is measured by Apple Watch while you sleep.")
        case .bloodOxygen: String(localized: "Blood oxygen comes from Apple Watch Series 6 or later in supported regions.")
        case .wristTemperature: String(localized: "Wrist temperature comes from Apple Watch Series 8 or later.")
        case .steps: String(localized: "Steps come from your iPhone or Apple Watch.")
        case .activeEnergy: String(localized: "Active energy comes from your iPhone or Apple Watch.")
        case .exerciseMinutes: String(localized: "Exercise minutes come from Apple Watch.")
        case .vo2Max: String(localized: "VO₂ max is estimated by Apple Watch during outdoor walks and runs.")
        case .weight: String(localized: "Weight appears when a scale or app logs it in Apple Health.")
        case .cycleDay: String(localized: "Cycle day appears when cycles are logged in Apple Health.")
        }
    }

    /// The vitals listed on the Vitals tab, in brief order, nudged by onboarding goals.
    static func vitalsOrder(goals: [String]) -> [MetricKind] {
        let wantsAll = goals.contains("all") || goals.isEmpty
        var scores: [MetricKind] = [.recovery, .sleep, .effort]
        if !wantsAll, goals.contains("sleep"), !goals.contains("recovery") {
            scores = [.sleep, .recovery, .effort]
        }
        let heart: [MetricKind] = [.hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature]
        let activity: [MetricKind] = [.steps, .vo2Max]
        let activityFirst = !wantsAll && goals.contains("activity") && !goals.contains("heart")
        let body = activityFirst ? activity + heart : heart + activity
        return scores + body + [.weight, .cycleDay]
    }

    /// Tint (wash / line colour) for a metric; Recovery follows its band.
    static func tint(_ kind: MetricKind, band: Band?) -> Color {
        switch kind {
        case .recovery: Theme.color(for: band ?? .steady)
        case .sleep: Theme.sleep
        case .effort: Theme.effort
        default: Theme.tint(kind)
        }
    }

    /// Ink (text and icon colour on a wash) for a metric.
    static func ink(_ kind: MetricKind, band: Band?) -> Color {
        switch kind {
        case .recovery: Theme.color(for: band ?? .steady)
        case .sleep: Theme.sleep
        case .effort: Theme.effort
        default: Theme.ink(kind)
        }
    }

    static func isScore(_ kind: MetricKind) -> Bool {
        switch kind {
        case .recovery, .sleep, .effort: true
        case .hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature,
             .steps, .activeEnergy, .exerciseMinutes, .vo2Max, .weight, .cycleDay: false
        }
    }
}
