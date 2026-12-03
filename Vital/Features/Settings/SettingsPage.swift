import SwiftUI

/// Pages pushed inside the Settings sheet.
enum SettingsPage: Hashable {
    case profile, dataSources, healthAccess, appIcon, units, aboutNumbers, privacy
}

struct SettingsDestination: View {
    let page: SettingsPage

    var body: some View {
        switch page {
        case .profile: ProfileSettingsPage()
        case .dataSources: DataSourcesPage()
        case .healthAccess: HealthAccessPage()
        case .appIcon: AppIconPage()
        case .units: UnitsPage()
        case .aboutNumbers: AboutNumbersPage()
        case .privacy: PrivacyPage()
        }
    }
}
