import SwiftUI
import VitalCore

/// Morning ready, bedtime nudge and weekly recap. Turning one on asks for permission when needed.
struct CheckInsSection: View {
    @Environment(AppServices.self) private var services
    @State private var permissionDenied = false

    var body: some View {
        @Bindable var settings = services.settings
        SettingsGroup("Check-ins") {
            SettingsToggleRow(icon: "sun.max", title: "Morning ready",
                              subtitle: Text("About 15 min after you wake"), isOn: $settings.morningNotification)
            SettingsDivider()
            SettingsToggleRow(icon: "bed.double", title: "Bedtime nudge",
                              subtitle: Text("30 min before your suggested bedtime"), isOn: $settings.bedtimeNotification)
            SettingsDivider()
            SettingsToggleRow(icon: "calendar", title: "Weekly recap",
                              subtitle: Text("Sundays at \(VitalFormat.clock(minutesSinceMidnight: 18 * 60))"),
                              isOn: $settings.weeklyRecap)
            if permissionDenied {
                Text("Notifications are off for \(Brand.name) in iOS Settings. Turn them on there to get check-ins.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 12)
            }
        }
        .onChange(of: settings.morningNotification) { _, on in apply(on) }
        .onChange(of: settings.bedtimeNotification) { _, on in apply(on) }
        .onChange(of: settings.weeklyRecap) { _, on in apply(on) }
    }

    private func apply(_ turnedOn: Bool) {
        Task {
            let settings = services.settings
            if turnedOn {
                let granted = await NotificationScheduler.shared.requestPermission()
                if !granted {
                    permissionDenied = true
                    settings.morningNotification = false
                    settings.bedtimeNotification = false
                    settings.weeklyRecap = false
                    return
                }
                permissionDenied = false
            }
            let today = DayMath.startOfDay(.now, calendar: .current)
            let report = await services.repository.report(for: today)
            await NotificationScheduler.shared.reschedule(settings: settings, report: report)
        }
    }
}
