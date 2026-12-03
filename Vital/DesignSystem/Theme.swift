import SwiftUI
import VitalCore

/// Semantic colour tokens. Every value is an asset colour set with Any (Light) + Dark appearances,
/// so views never branch on the colour scheme. Compiled into the app AND the widget extension:
/// keep this file free of UIKit / app-only types.
nonisolated enum Theme {
    // MARK: Base
    static let night = Color("night")
    /// Onboarding / paywall base. Always dark.
    static let deepNight = Color("deepNight")
    static let surface = Color("surface")
    static let surfaceRaised = Color("surfaceRaised")
    static let stroke = Color("stroke")
    static let glowTeal = Color("glowTeal")
    static let textPrimary = Color("textPrimary")
    static let textSecondary = Color("textSecondary")
    static let textTertiary = Color("textTertiary")
    /// Units and range labels on Vitals tint washes.
    static let washText2 = Color("washText2")
    /// Ink drawn on top of bright fills (#0E1216 in both appearances).
    static let onAccent = Color("onAccent")

    // MARK: Scores
    static let sleep = Color("sleep")
    static let effort = Color("effort")
    static let thriving = Color("thriving")
    static let steady = Color("steady")
    static let low = Color("low")
    /// Vivid amber for chart fills (the deeper Light `steady` is for text only).
    static let steadyFill = Color("steadyFill")

    // MARK: Sleep stages
    static let stageAwake = Color("stageAwake")
    static let stageREM = Color("stageREM")
    static let stageCore = Color("stageCore")
    static let stageDeep = Color("stageDeep")

    // MARK: Stress
    static let calm = Color("calm")
    static let balanced = Color("balanced")
    static let elevated = Color("elevated")
    static let high = Color("high")

    // MARK: Orb
    static let orbTeal = Color("orbTeal")
    static let orbLavender = Color("orbLavender")
    static let orbPeach = Color("orbPeach")

    // MARK: Metric tints (washes) and inks (text / icons on washes)
    static func tint(_ metric: MetricKind) -> Color {
        switch metric {
        case .recovery: thriving
        case .sleep: sleep
        case .effort: effort
        case .hrv: Color("tintHRV")
        case .restingHeartRate: Color("tintRHR")
        case .respiratoryRate: Color("tintResp")
        case .bloodOxygen: Color("tintSpO2")
        case .wristTemperature: Color("tintTemp")
        case .steps, .activeEnergy, .exerciseMinutes: Color("tintSteps")
        case .vo2Max: Color("tintVO2")
        case .weight: Color("tintWeight")
        case .cycleDay: Color("tintCycle")
        }
    }

    static func ink(_ metric: MetricKind) -> Color {
        switch metric {
        case .recovery: thriving
        case .sleep: sleep
        case .effort: effort
        case .hrv: Color("inkHRV")
        case .restingHeartRate: Color("inkRHR")
        case .respiratoryRate: Color("inkResp")
        case .bloodOxygen: Color("inkSpO2")
        case .wristTemperature: Color("inkTemp")
        case .steps, .activeEnergy, .exerciseMinutes: Color("inkSteps")
        case .vo2Max: Color("inkVO2")
        case .weight: Color("inkWeight")
        case .cycleDay: Color("inkCycle")
        }
    }

    /// SF Symbol for a metric (always drawn at `.medium` weight).
    static func symbol(for metric: MetricKind) -> String {
        switch metric {
        case .recovery: "leaf"
        case .sleep: "moon"
        case .effort: "flame"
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
        case .cycleDay: "circle.dashed"
        }
    }

    static func color(for band: Band) -> Color {
        switch band {
        case .thriving: thriving
        case .steady: steady
        case .low: low
        }
    }

    /// Bar / chart fill for a band (Steady uses the vivid amber in both appearances).
    static func fill(for band: Band) -> Color {
        switch band {
        case .thriving: thriving
        case .steady: steadyFill
        case .low: low
        }
    }

    static func color(for stress: StressLevel) -> Color {
        switch stress {
        case .calm: calm
        case .balanced: balanced
        case .elevated: elevated
        case .high: high
        }
    }

    static func color(for stage: SleepStage) -> Color {
        switch stage {
        case .awake: stageAwake
        case .rem: stageREM
        case .core, .asleepUnspecified: stageCore
        case .deep: stageDeep
        case .inBed: textTertiary
        }
    }

    // MARK: Layout
    static let margin: CGFloat = 20

    nonisolated enum Radius {
        static let card: CGFloat = 24
        static let vital: CGFloat = 28
        static let tile: CGFloat = 20
        static let chip: CGFloat = 10
    }

    nonisolated enum Space {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }
}
