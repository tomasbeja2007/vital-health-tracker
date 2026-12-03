import SwiftUI
import VitalCore

/// Avatar · date pill · sync dot for the Vitals tab.
struct VitalsTopBar: View {
    @Environment(AppServices.self) private var services

    private var calendar: Calendar { .current }
    private var today: Date { DayMath.startOfDay(.now, calendar: calendar) }
    private var earliest: Date { DayMath.adding(days: -365, to: today, calendar: calendar) }
    private var isToday: Bool { calendar.isDate(services.selectedDay, inSameDayAs: today) }
    private var canGoBack: Bool { services.selectedDay > earliest }

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            AvatarButton(initials: VitalsText.initials(services.settings.profile.name)) {
                services.showSettings = true
            }
            .accessibilityLabel(Text("Profile and settings"))
            Spacer(minLength: 0)
            DatePill(date: services.selectedDay, isToday: isToday, canGoBack: canGoBack,
                     onPrevious: { step(-1) }, onNext: { step(1) })
            Spacer(minLength: 0)
            VitalsSyncDot()
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, Theme.Space.xs)
        .sensoryFeedback(.selection, trigger: services.selectedDay)
    }

    private func step(_ delta: Int) {
        let target = DayMath.startOfDay(DayMath.adding(days: delta, to: services.selectedDay, calendar: calendar), calendar: calendar)
        guard target <= today, target >= earliest else { return }
        services.selectedDay = target
    }
}
