import Foundation

/// The App Group shared by the app and the widget extension.
/// The identifier is defined once, in `project.yml` (`APP_GROUP_ID`), and reaches code through the
/// `AppGroupIdentifier` key that both Info.plists carry.
nonisolated enum AppGroup {
    static let identifier: String = {
        let value = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String ?? ""
        if value.hasPrefix("group."), !value.contains("$(") { return value }
        return fallbackIdentifier
    }()

    /// Used only when the Info.plist key is missing (e.g. a SwiftUI preview host).
    static let fallbackIdentifier = "group.com.example.vital"

    /// Shared defaults (appearance mirror, widget settings). Falls back to `.standard` if the suite is unavailable.
    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }

    /// The shared container (widget snapshot JSON). `nil` when the entitlement is missing.
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }
}
