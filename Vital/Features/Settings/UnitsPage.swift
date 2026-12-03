import SwiftUI

/// Auto (follows the region) / Metric / Imperial.
struct UnitsPage: View {
    @Environment(AppServices.self) private var services

    static var regionIsMetric: Bool { Locale.current.measurementSystem == .metric }

    static func title(for mode: UnitsMode) -> String {
        switch mode {
        case .auto: regionIsMetric ? String(localized: "Auto (metric)") : String(localized: "Auto (imperial)")
        case .metric: String(localized: "Metric")
        case .imperial: String(localized: "Imperial")
        }
    }

    var body: some View {
        let settings = services.settings
        SettingsSubpage("Units") {
            SettingsGroup("Units") {
                SettingsChoiceRow(title: "Auto", subtitle: Text(Self.title(for: .auto)),
                                  isSelected: settings.units == .auto) { settings.units = .auto }
                SettingsDivider()
                SettingsChoiceRow(title: "Metric", subtitle: Text("Kilometres, kilograms, °C"),
                                  isSelected: settings.units == .metric) { settings.units = .metric }
                SettingsDivider()
                SettingsChoiceRow(title: "Imperial", subtitle: Text("Miles, pounds, °F"),
                                  isSelected: settings.units == .imperial) { settings.units = .imperial }
            }
        }
    }
}
