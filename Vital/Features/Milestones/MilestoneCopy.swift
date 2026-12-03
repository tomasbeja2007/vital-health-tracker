import SwiftUI
import VitalCore

/// Names and lines for each milestone. "!" is allowed only in the reveal titles.
enum MilestoneCopy {
    static func shortTitle(_ kind: MilestoneKind) -> LocalizedStringKey {
        switch kind {
        case .firstNight: "First night"
        case .sevenBedtimes: "7 bedtimes"
        case .thirtyDays: "30 days"
        case .thrivingWeek: "Thriving week"
        case .hundredKSteps: "100k steps"
        case .hrvHigh: "HRV high"
        }
    }

    static func revealTitle(_ kind: MilestoneKind) -> LocalizedStringKey {
        switch kind {
        case .firstNight: "Your first night!"
        case .sevenBedtimes: "Seven steady bedtimes!"
        case .thirtyDays: "Thirty days of you!"
        case .thrivingWeek: "A Thriving week!"
        case .hundredKSteps: "100,000 steps in a week!"
        case .hrvHigh: "A new HRV high!"
        }
    }

    static func detail(_ kind: MilestoneKind) -> LocalizedStringKey {
        switch kind {
        case .firstNight: "Your first night is in. Three more and your scores begin."
        case .sevenBedtimes: "Seven bedtimes within 30 minutes of each other. Your body notices."
        case .thirtyDays: "A full month of mornings. Your baselines are now truly yours."
        case .thrivingWeek: "Seven days with Recovery in the Thriving band. That rhythm is working."
        case .hundredKSteps: "One hundred thousand steps in seven days. Every one of them counted."
        case .hrvHigh: "Your heart rate variability reached a new personal high."
        }
    }
}
