import Foundation

/// The small summary the app writes for the widgets after every refresh.
/// Compiled into the app AND the widget extension, so it may only use Foundation.
nonisolated struct WidgetSnapshot: Codable, Sendable, Hashable {
    var date: Date
    var sleep: Int?
    var recovery: Int?
    /// Effort 0–100 (%).
    var effort: Int?
    /// `Band.rawValue` of today's Recovery.
    var band: String?
    var headline: String
    var hrv: Double?
    var restingHR: Double?
    /// `AppearanceMode.rawValue` ("dark", "light", "system").
    var appearance: String
    var updatedAt: Date

    init(date: Date, sleep: Int?, recovery: Int?, effort: Int?, band: String?, headline: String,
         hrv: Double?, restingHR: Double?, appearance: String, updatedAt: Date) {
        self.date = date
        self.sleep = sleep
        self.recovery = recovery
        self.effort = effort
        self.band = band
        self.headline = headline
        self.hrv = hrv
        self.restingHR = restingHR
        self.appearance = appearance
        self.updatedAt = updatedAt
    }

    /// Widget gallery / placeholder content (the demo morning: Thriving 78).
    static let placeholder = WidgetSnapshot(
        date: .now, sleep: 84, recovery: 78, effort: 62, band: "thriving",
        headline: String(localized: "Your body is ready for a full day."),
        hrv: 64, restingHR: 52, appearance: "dark", updatedAt: .now
    )
}
