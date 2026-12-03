import SwiftUI
import VitalCore

/// Avatar · date pill · sync dot, over the scene.
struct TodayTopBar: View {
    @Environment(AppServices.self) private var services

    private var calendar: Calendar { .current }
    private var today: Date { DayMath.startOfDay(.now, calendar: calendar) }
    private var isToday: Bool { calendar.isDate(services.selectedDay, inSameDayAs: today) }
    private var earliest: Date { DayMath.adding(days: -365, to: today, calendar: calendar) }
    private var canGoBack: Bool { services.selectedDay > earliest }

    var body: some View {
        HStack {
            AvatarButton(initials: TodayFormat.initials(services.settings.profile.name)) {
                services.showSettings = true
            }
            .accessibilityLabel(Text("Profile and settings"))
            Spacer(minLength: Theme.Space.s)
            DatePill(date: services.selectedDay, isToday: isToday, canGoBack: canGoBack,
                     onPrevious: { step(-1) }, onNext: { step(1) })
            Spacer(minLength: Theme.Space.s)
            TodaySyncDot()
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, Theme.margin)
        .sensoryFeedback(.selection, trigger: services.selectedDay)
    }

    private func step(_ delta: Int) {
        let target = DayMath.adding(days: delta, to: services.selectedDay, calendar: calendar)
        guard target <= today, target >= earliest else { return }
        services.selectedDay = DayMath.startOfDay(target, calendar: calendar)
    }
}

/// Calm-teal dot: solid when synced, faint while the first sync is still running.
struct TodaySyncDot: View {
    @Environment(AppServices.self) private var services

    private var label: String {
        guard let updated = services.repository.lastUpdated else { return String(localized: "Not synced yet") }
        return String(localized: "Updated \(TodayFormat.time(updated))")
    }

    var body: some View {
        Circle()
            .fill(services.repository.lastUpdated == nil ? Theme.textTertiary : Theme.calm)
            .frame(width: 8, height: 8)
            .opacity(services.repository.isLoading ? 0.45 : 1)
            .animation(.smooth, value: services.repository.isLoading)
            .accessibilityElement()
            .accessibilityLabel(label)
    }
}
