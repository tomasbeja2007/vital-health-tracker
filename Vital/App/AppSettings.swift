import SwiftUI
import UIKit
import VitalCore

enum AppearanceMode: String, CaseIterable, Codable { case dark, light, system }
enum UnitsMode: String, CaseIterable, Codable { case auto, metric, imperial }

/// User preferences, persisted in UserDefaults (plain stored properties written in `didSet`).
/// `appearance` uses the key "appearance" (same as `@AppStorage("appearance")`) and is mirrored
/// into the App Group so widgets match.
@Observable
final class AppSettings {
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let mirrorsToAppGroup: Bool
    /// Called after `profile`, `goals` or `wearable` actually change (AppServices mirrors them into SwiftData).
    /// `rescore` is true only when an input of the scoring maths changed (birth year, sleep need, sleep source).
    @ObservationIgnored var onProfileChange: ((_ rescore: Bool) -> Void)? = nil
    /// Called after `appearance` changes (AppServices refreshes the widget snapshot).
    @ObservationIgnored var onAppearanceChange: (() -> Void)? = nil

    var appearance: AppearanceMode {
        didSet {
            defaults.set(appearance.rawValue, forKey: Keys.appearance)
            if mirrorsToAppGroup { AppGroup.defaults.set(appearance.rawValue, forKey: Keys.appearance) }
            onAppearanceChange?()
        }
    }
    var scenesEnabled: Bool { didSet { defaults.set(scenesEnabled, forKey: Keys.scenes) } }
    var units: UnitsMode { didSet { defaults.set(units.rawValue, forKey: Keys.units) } }
    var appIcon: String? {
        didSet {
            defaults.set(appIcon, forKey: Keys.appIcon)
            applyAppIcon()
        }
    }
    var morningNotification: Bool { didSet { defaults.set(morningNotification, forKey: Keys.morning) } }
    var bedtimeNotification: Bool { didSet { defaults.set(bedtimeNotification, forKey: Keys.bedtime) } }
    var weeklyRecap: Bool { didSet { defaults.set(weeklyRecap, forKey: Keys.weekly) } }
    var hasCompletedOnboarding: Bool { didSet { defaults.set(hasCompletedOnboarding, forKey: Keys.onboarding) } }
    var hasSeenDownsell: Bool { didSet { defaults.set(hasSeenDownsell, forKey: Keys.downsell) } }
    var profile: ProfileInputs {
        didSet {
            guard profile != oldValue else { return }
            defaults.set(try? JSONEncoder().encode(profile), forKey: Keys.profile)
            onProfileChange?(Self.affectsScores(profile, oldValue))
        }
    }
    var goals: [String] {
        didSet {
            guard goals != oldValue else { return }
            defaults.set(goals, forKey: Keys.goals)
            onProfileChange?(false)
        }
    }
    var wearable: String? {
        didSet {
            guard wearable != oldValue else { return }
            defaults.set(wearable, forKey: Keys.wearable)
            onProfileChange?(false)
        }
    }
    var trackingSince: Date? { didSet { defaults.set(trackingSince, forKey: Keys.trackingSince) } }

    /// DEBUG overrides (set from launch arguments or the Developer section). Always nil in Release.
    var forcedTimeOfDay: TimeOfDay? = nil
    var forcedBand: Band? = nil

    /// `.dark` by default, `.light` when the toggle is on, nil (follow iOS) with Match system.
    var preferredColorScheme: ColorScheme? {
        switch appearance {
        case .dark: .dark
        case .light: .light
        case .system: nil
        }
    }

    init(defaults: UserDefaults = .standard, mirrorsToAppGroup: Bool = true) {
        self.defaults = defaults
        self.mirrorsToAppGroup = mirrorsToAppGroup
        appearance = defaults.string(forKey: Keys.appearance).flatMap(AppearanceMode.init(rawValue:)) ?? .dark
        scenesEnabled = defaults.object(forKey: Keys.scenes) as? Bool ?? true
        units = defaults.string(forKey: Keys.units).flatMap(UnitsMode.init(rawValue:)) ?? .auto
        appIcon = defaults.string(forKey: Keys.appIcon)
        morningNotification = defaults.bool(forKey: Keys.morning)
        bedtimeNotification = defaults.bool(forKey: Keys.bedtime)
        weeklyRecap = defaults.bool(forKey: Keys.weekly)
        hasCompletedOnboarding = defaults.bool(forKey: Keys.onboarding)
        hasSeenDownsell = defaults.bool(forKey: Keys.downsell)
        profile = defaults.data(forKey: Keys.profile).flatMap { try? JSONDecoder().decode(ProfileInputs.self, from: $0) } ?? ProfileInputs()
        goals = defaults.stringArray(forKey: Keys.goals) ?? []
        wearable = defaults.string(forKey: Keys.wearable)
        trackingSince = defaults.object(forKey: Keys.trackingSince) as? Date
        if mirrorsToAppGroup { AppGroup.defaults.set(appearance.rawValue, forKey: Keys.appearance) }
    }

    /// Name-only edits never rescore; these three fields feed the engine.
    private static func affectsScores(_ new: ProfileInputs, _ old: ProfileInputs) -> Bool {
        new.birthYear != old.birthYear || new.sleepNeedOverride != old.sleepNeedOverride
            || new.preferredSleepSourceID != old.preferredSleepSourceID
    }

    private func applyAppIcon() {
        guard mirrorsToAppGroup, UIApplication.shared.supportsAlternateIcons,
              UIApplication.shared.alternateIconName != appIcon else { return }
        let name = appIcon
        Task { try? await UIApplication.shared.setAlternateIconName(name) }
    }

    enum Keys {
        static let appearance = "appearance"
        static let scenes = "scenesEnabled"
        static let units = "units"
        static let appIcon = "appIcon"
        static let morning = "notifications.morning"
        static let bedtime = "notifications.bedtime"
        static let weekly = "notifications.weekly"
        static let onboarding = "hasCompletedOnboarding"
        static let downsell = "hasSeenDownsell"
        static let profile = "profile"
        static let goals = "goals"
        static let wearable = "wearable"
        static let trackingSince = "trackingSince"
        static let demoMode = "demoMode"
        static let healthRequested = "healthAuthorizationRequested"
    }
}
