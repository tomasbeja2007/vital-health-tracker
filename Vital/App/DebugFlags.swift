#if DEBUG
import Foundation
import VitalCore

/// DEBUG-only launch arguments (compiled out of Release):
/// -VitalSkipPaywall, -VitalDemoData, -VitalResetOnboarding,
/// -VitalTimeOfDay dawn|day|dusk|night, -VitalRecoveryBand thriving|steady|low, -VitalAppearance dark|light|system
enum DebugFlags {
    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static var skipPaywall: Bool { arguments.contains("-VitalSkipPaywall") }
    static var demoData: Bool { arguments.contains("-VitalDemoData") }
    static var resetOnboarding: Bool { arguments.contains("-VitalResetOnboarding") }
    static var timeOfDay: TimeOfDay? { value(after: "-VitalTimeOfDay").flatMap(TimeOfDay.init(rawValue:)) }
    static var band: Band? { value(after: "-VitalRecoveryBand").flatMap(Band.init(rawValue:)) }
    static var appearance: AppearanceMode? { value(after: "-VitalAppearance").flatMap(AppearanceMode.init(rawValue:)) }

    /// The argument following `flag`, lowercased.
    static func value(after flag: String) -> String? {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1].lowercased()
    }

    /// Applied once at launch, before the first frame.
    static func apply(to settings: AppSettings) {
        if resetOnboarding {
            settings.hasCompletedOnboarding = false
            settings.hasSeenDownsell = false
        } else if skipPaywall {
            // Skipping the paywall is for screenshots and dev runs: land in the app.
            settings.hasCompletedOnboarding = true
        }
        if let timeOfDay { settings.forcedTimeOfDay = timeOfDay }
        if let band { settings.forcedBand = band }
        if let appearance { settings.appearance = appearance }
        if demoData, settings.profile.name.isEmpty {
            settings.profile.name = "Jordan"
        }
    }
}
#endif
