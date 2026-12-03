import SwiftUI

/// Light mode (with "Match system" beneath it), scenes, app icon and units.
struct AppearanceSection: View {
    @Environment(AppServices.self) private var services

    var body: some View {
        @Bindable var settings = services.settings
        let crossfade = Animation.easeInOut(duration: 0.35)
        SettingsGroup("Appearance") {
            SettingsToggleRow(icon: "sun.max", title: "Light mode",
                              subtitle: Text("\(Brand.name) is designed dark first"),
                              isOn: $settings.settingsLightMode.animation(crossfade),
                              isDisabled: settings.appearance == .system)
            SettingsToggleRow(icon: nil, title: "Match system", isOn: $settings.settingsMatchesSystem.animation(crossfade))
            SettingsDivider()
            SettingsToggleRow(icon: "mountain.2", title: "Scenes",
                              subtitle: Text("Landscapes on Today. Off shows a quiet gradient."),
                              isOn: $settings.scenesEnabled)
            SettingsDivider()
            NavigationLink(value: SettingsPage.appIcon) {
                SettingsRow(icon: "paintbrush", title: "App icon") {
                    SettingsChevron(value: AppIconOption.title(for: settings.appIcon))
                }
            }
            SettingsDivider()
            NavigationLink(value: SettingsPage.units) {
                SettingsRow(icon: "ruler", title: "Units") {
                    SettingsChevron(value: UnitsPage.title(for: settings.units))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Toggle-shaped views of the three-way appearance setting (Settings-only helpers).
extension AppSettings {
    var settingsLightMode: Bool {
        get { appearance == .light }
        set { appearance = newValue ? .light : .dark }
    }

    var settingsMatchesSystem: Bool {
        get { appearance == .system }
        set { appearance = newValue ? .system : .dark }
    }
}
