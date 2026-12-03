import Foundation
import VitalCore

/// Original "About this metric" copy for Metric detail.
enum VitalsAboutCopy {
    static func text(_ kind: MetricKind) -> String {
        switch kind {
        case .recovery:
            String(localized: "Recovery blends last night's HRV, resting heart rate, respiratory rate and sleep into one number from 0 to 100. Each part is compared with your own 30-day range, so a 70 means a good morning for you, not for an average person. Thriving is 67 and up, Steady 34 to 66, Low 33 and below.")
        case .sleep:
            String(localized: "Sleep weighs how long you slept against what you need, how much of your time in bed was spent asleep, how regular your bedtime was and how much deep and REM sleep you got. Your need adapts to the effort of the day before and any sleep you owe.")
        case .effort:
            String(localized: "Effort reflects how much load your heart carried today, from 0 to 100%. Minutes in higher heart rate zones count for more than easy minutes, and the scale gets harder to climb the higher you go. The suggested range follows this morning's recovery.")
        case .hrv:
            String(localized: "HRV is the small variation in time between heartbeats, measured while you sleep. Higher than your own usual tends to mean your body has recovered well. It swings from night to night, so \(Brand.name) compares you only with your own 30-day range, and only with readings from the same device.")
        case .restingHeartRate:
            String(localized: "Resting heart rate is your lowest steady heart rate, usually reached during sleep. A few beats above your usual can follow a late meal, alcohol, a hard session or the start of a cold. Over months, regular training tends to bring it down.")
        case .respiratoryRate:
            String(localized: "Respiratory rate counts your breaths per minute while you sleep. It is one of the steadiest signals the body has, so even a small rise above your usual range is worth noticing alongside your other vitals.")
        case .bloodOxygen:
            String(localized: "Blood oxygen is the share of your red blood cells carrying oxygen, measured in the background, mostly at night. Most readings sit between 95 and 100%. Altitude, a loose band or movement can pull a single reading down.")
        case .wristTemperature:
            String(localized: "Wrist temperature is shown as the difference from your own usual sleeping temperature. Small shifts follow your environment, your cycle, alcohol or a cold coming on. A change of half a degree or more is outside your usual range.")
        case .steps:
            String(localized: "Steps count every step your iPhone and watch pick up, merged so nothing is counted twice. Your range comes from your own last 30 days rather than a fixed goal.")
        case .activeEnergy:
            String(localized: "Active energy is the energy you burn through movement, on top of what your body uses at rest. It rises with walking, training and busy days on your feet.")
        case .exerciseMinutes:
            String(localized: "Exercise minutes count every minute of movement at the intensity of a brisk walk or more, as measured by your watch.")
        case .vo2Max:
            String(localized: "VO₂ max estimates how much oxygen your body can use during hard effort, in millilitres per kilogram per minute. It is one of the best long-term markers of fitness and changes slowly, over weeks rather than days.")
        case .weight:
            String(localized: "Weight comes from your scale or the app where you log it. Day-to-day changes are mostly water, so the 30-day picture says more than any single morning.")
        case .cycleDay:
            String(localized: "Cycle day counts the days since the start of your last logged period. Resting heart rate, HRV and wrist temperature often shift across the cycle, which is worth keeping in mind when reading your other vitals.")
        }
    }
}
