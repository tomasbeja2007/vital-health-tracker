import Foundation

/// The single home of the product name and its public links. UI code never writes the name itself:
/// `Text("\(Brand.name) only reads.")`.
nonisolated enum Brand {
    static let name = "Vital"
    static let subtitle = "Health Tracker"

    static let supportEmail = "support@example.com"
    /// Placeholder — a privacy policy URL is required for HealthKit apps. Replace before submission.
    static let privacyPolicyURL: URL = link("https://example.com/vital/privacy")
    /// Apple's standard licensed application end user licence agreement.
    static let termsURL: URL = link("https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")
    /// Placeholder App Store ID (used for the review / share link). Replace after creating the app record.
    static let appStoreID = "0000000000"

    static var supportMailURL: URL { link("mailto:\(supportEmail)") }
    static var appStoreURL: URL { link("https://apps.apple.com/app/id\(appStoreID)") }
    static var writeReviewURL: URL { link("https://apps.apple.com/app/id\(appStoreID)?action=write-review") }

    /// Builds a URL from a known-good literal without force-unwrapping.
    private static func link(_ string: String) -> URL {
        if let url = URL(string: string) { return url }
        return URL(fileURLWithPath: "/")
    }
}
