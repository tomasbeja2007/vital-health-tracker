import SwiftUI
import VitalCore

/// Name, birth year (optional, sharpens max heart rate) and sleep need (Auto or 7h–10h).
struct ProfileSettingsPage: View {
    @Environment(AppServices.self) private var services

    private var years: [Int] {
        let current = Calendar.current.component(.year, from: .now)
        return Array((1930...(current - 13)).reversed())
    }

    var body: some View {
        @Bindable var settings = services.settings
        SettingsSubpage("Profile") {
            SettingsGroup("Name") {
                TextField("Your name", text: $settings.profile.name)
                    .font(.vBody)
                    .foregroundStyle(Theme.textPrimary)
                    .tint(Theme.calm)
                    .textContentType(.givenName)
                    .frame(minHeight: 52)
            }
            SettingsGroup("Birth year") {
                Picker("Birth year", selection: $settings.profile.birthYear) {
                    Text("Not set").tag(Int?.none)
                    ForEach(years, id: \.self) { year in
                        Text(verbatim: String(year)).tag(Int?.some(year))
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 150)
                caption("Used only to estimate your maximum heart rate, which sharpens your zones.")
            }
            SettingsGroup("Sleep need") {
                SettingsToggleRow(icon: "moon", title: "Auto",
                                  subtitle: Text("Adjusts after hard days and short nights"),
                                  isOn: $settings.settingsAutoSleepNeed)
                if settings.profile.sleepNeedOverride != nil {
                    SettingsDivider()
                    HStack {
                        Text("Each night").font(.vBody.weight(.medium)).foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(VitalFormat.duration(minutes: settings.settingsSleepNeed))
                            .font(.vMetric(19))
                            .foregroundStyle(Theme.sleep)
                            .contentTransition(.numericText())
                    }
                    .padding(.top, 12)
                    Slider(value: $settings.settingsSleepNeed, in: 420...600, step: 15)
                        .tint(Theme.sleep)
                        .padding(.bottom, 12)
                        .accessibilityValue(Text(VitalFormat.duration(minutes: settings.settingsSleepNeed)))
                }
            }
        }
        .onDisappear { Task { await services.repository.refresh() } }
    }

    private func caption(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.vCaption)
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 12)
    }
}

extension AppSettings {
    /// Sleep-need override as two controls: Auto on/off and the minutes (7h–10h).
    var settingsAutoSleepNeed: Bool {
        get { profile.sleepNeedOverride == nil }
        set { profile.sleepNeedOverride = newValue ? nil : 480 }
    }

    var settingsSleepNeed: Double {
        get { profile.sleepNeedOverride ?? 480 }
        set { profile.sleepNeedOverride = min(max(newValue, 420), 600) }
    }
}

#Preview {
    NavigationStack { ProfileSettingsPage() }
        .previewServices()
}
