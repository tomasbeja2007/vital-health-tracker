import SwiftUI
import VitalCore

/// Words and symbols shared by Today, the detail screens and the morning reveal.
/// A namespace (not extensions on VitalCore types) so it never collides with other features.
enum TodayCopy {
    static func band(_ band: Band) -> String {
        switch band {
        case .thriving: String(localized: "Thriving")
        case .steady: String(localized: "Steady")
        case .low: String(localized: "Low")
        }
    }

    static func stress(_ level: StressLevel) -> String {
        switch level {
        case .calm: String(localized: "Calm")
        case .balanced: String(localized: "Balanced")
        case .elevated: String(localized: "Elevated")
        case .high: String(localized: "High")
        }
    }

    static func workout(_ kind: WorkoutKind) -> String {
        switch kind {
        case .run: String(localized: "Outdoor run")
        case .walk: String(localized: "Walk")
        case .cycle: String(localized: "Ride")
        case .swim: String(localized: "Swim")
        case .strength: String(localized: "Strength")
        case .yoga: String(localized: "Yoga")
        case .hiit: String(localized: "Intervals")
        case .other: String(localized: "Workout")
        }
    }

    static func workoutSymbol(_ kind: WorkoutKind) -> String {
        switch kind {
        case .run: "figure.run"
        case .walk: "figure.walk"
        case .cycle: "figure.outdoor.cycle"
        case .swim: "figure.pool.swim"
        case .strength: "figure.strengthtraining.traditional"
        case .yoga: "figure.yoga"
        case .hiit: "figure.highintensity.intervaltraining"
        case .other: "figure.mixed.cardio"
        }
    }

    static func metric(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: String(localized: "Recovery")
        case .sleep: String(localized: "Sleep")
        case .effort: String(localized: "Effort")
        case .hrv: String(localized: "HRV")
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

    /// Unit shown next to a metric value (locale-free units only; energy stays kcal).
    static func unit(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery, .sleep, .effort, .bloodOxygen: "%"
        case .hrv: String(localized: "ms")
        case .restingHeartRate: String(localized: "bpm")
        case .respiratoryRate: String(localized: "br/min")
        case .wristTemperature: "°C"
        case .steps: String(localized: "steps")
        case .activeEnergy: String(localized: "kcal")
        case .exerciseMinutes: String(localized: "min")
        case .vo2Max: String(localized: "ml/kg·min")
        case .weight: String(localized: "kg")
        case .cycleDay: String(localized: "day")
        }
    }

    static func digits(_ kind: MetricKind) -> Int {
        switch kind {
        case .respiratoryRate, .wristTemperature, .vo2Max, .weight: 1
        default: 0
        }
    }

    static func symbol(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery: "bolt.heart"
        case .sleep: "moon"
        case .effort: "figure.run"
        case .hrv: "waveform.path.ecg"
        case .restingHeartRate: "heart"
        case .respiratoryRate: "lungs"
        case .bloodOxygen: "drop"
        case .wristTemperature: "thermometer.medium"
        case .steps: "figure.walk"
        case .activeEnergy: "flame"
        case .exerciseMinutes: "figure.run"
        case .vo2Max: "wind"
        case .weight: "scalemass"
        case .cycleDay: "circle.dotted"
        }
    }

    /// Icon tint for a metric chip; scores use their score colours.
    static func tint(_ kind: MetricKind) -> Color {
        switch kind {
        case .sleep: Theme.sleep
        case .effort, .exerciseMinutes: Theme.effort
        case .recovery: Theme.thriving
        default: Theme.ink(kind)
        }
    }

    /// "Recovery, 78 percent, Thriving" style labels for VoiceOver.
    static func scoreAccessibility(_ title: String, value: Int?, band: Band? = nil) -> String {
        guard let value else { return String(localized: "\(title), no score yet") }
        if let band {
            return String(localized: "\(title), \(value) percent, \(Self.band(band))")
        }
        return String(localized: "\(title), \(value) percent")
    }
}
