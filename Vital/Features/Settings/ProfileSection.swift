import SwiftUI
import VitalCore

/// Profile rows on the main sheet; all open the Profile page.
struct ProfileSection: View {
    @Environment(AppServices.self) private var services

    var body: some View {
        let profile = services.settings.profile
        SettingsGroup("Profile") {
            NavigationLink(value: SettingsPage.profile) {
                SettingsRow(icon: "person", title: "Name") {
                    SettingsChevron(value: profile.name.isEmpty ? nil : profile.name)
                }
            }
            SettingsDivider()
            NavigationLink(value: SettingsPage.profile) {
                SettingsRow(icon: "calendar", title: "Birth year", subtitle: Text("Sharpens your heart-rate zones")) {
                    SettingsChevron(value: profile.birthYear.map { String($0) })
                }
            }
            SettingsDivider()
            NavigationLink(value: SettingsPage.profile) {
                SettingsRow(icon: "moon", title: "Sleep need",
                            subtitle: Text("Auto adjusts after hard days and short nights")) {
                    SettingsChevron(value: profile.sleepNeedOverride.map { VitalFormat.duration(minutes: $0) }
                                    ?? String(localized: "Auto"))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

/// Data sources and Health access.
struct DataSection: View {
    @Environment(AppServices.self) private var services
    @State private var sleepSource: String?

    var body: some View {
        SettingsGroup("Data") {
            NavigationLink(value: SettingsPage.dataSources) {
                SettingsRow(icon: "applewatch", title: "Data sources", subtitle: sourceText) {
                    SettingsChevron()
                }
            }
            SettingsDivider()
            NavigationLink(value: SettingsPage.healthAccess) {
                SettingsRow(icon: "heart", title: "Health access",
                            subtitle: Text("Apple doesn't let apps see which types you allowed. Review them in Settings.")) {
                    SettingsChevron()
                }
            }
        }
        .buttonStyle(.plain)
        .task { sleepSource = await services.repository.sourceName(for: .sleep) }
    }

    private var sourceText: Text {
        if let sleepSource { return Text("Sleep from \(sleepSource)") }
        return Text("Which devices feed each metric")
    }
}
