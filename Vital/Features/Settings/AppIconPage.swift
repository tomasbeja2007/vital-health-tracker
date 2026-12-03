import SwiftUI
import UIKit

/// The three app icons. Names match the alternate icon sets in the asset catalog.
enum AppIconOption: CaseIterable, Identifiable {
    case standard, night, mono

    var id: Self { self }

    var iconName: String? {
        switch self {
        case .standard: nil
        case .night: "AppIconNight"
        case .mono: "AppIconMono"
        }
    }

    var symbol: String {
        switch self {
        case .standard: "sun.horizon"
        case .night: "moon.stars"
        case .mono: "circle.lefthalf.filled"
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .standard: "Default"
        case .night: "Night"
        case .mono: "Mono"
        }
    }

    static func title(for iconName: String?) -> String {
        switch iconName {
        case "AppIconNight": String(localized: "Night")
        case "AppIconMono": String(localized: "Mono")
        default: String(localized: "Default")
        }
    }
}

struct AppIconPage: View {
    @Environment(AppServices.self) private var services
    @State private var failed = false

    var body: some View {
        SettingsSubpage("App icon") {
            SettingsGroup("Icon") {
                ForEach(AppIconOption.allCases) { option in
                    if option != .standard { SettingsDivider() }
                    SettingsChoiceRow(icon: option.symbol, title: option.title,
                                      isSelected: services.settings.appIcon == option.iconName) {
                        select(option)
                    }
                }
            }
            if failed {
                Text("The icon couldn't be changed right now. Try again in a moment.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 4)
            }
        }
    }

    private func select(_ option: AppIconOption) {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        guard UIApplication.shared.alternateIconName != option.iconName else {
            services.settings.appIcon = option.iconName
            return
        }
        Task {
            do {
                try await UIApplication.shared.setAlternateIconName(option.iconName)
                services.settings.appIcon = option.iconName
                failed = false
            } catch {
                failed = true
            }
        }
    }
}
