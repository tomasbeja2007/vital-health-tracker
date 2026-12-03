import SwiftUI
import VitalCore

/// Press feedback for card links (snappy 0.25, scale 0.97) that keeps NavigationLink taps intact.
struct VitalsPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(.rect)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.vPress, value: configuration.isPressed)
    }
}

/// Small text helpers shared by the Vitals and Trends tabs.
enum VitalsText {
    /// "JL" from "Jordan Lee"; the first letter of the brand when no name is set.
    static func initials(_ name: String) -> String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        guard !letters.isEmpty else { return String(Brand.name.prefix(1)) }
        return String(letters).uppercased()
    }

    /// "Tue, Mar 10"
    static func shortDay(_ day: Date) -> String {
        day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// "Night of Mon, Mar 9" — the night that ended on the morning of `day`.
    static func nightOf(_ day: Date, calendar: Calendar) -> String {
        let evening = DayMath.adding(days: -1, to: day, calendar: calendar)
        return String(localized: "Night of \(shortDay(evening))")
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }
}

/// Calm-teal sync dot; grey until the first sync, faint while refreshing.
struct VitalsSyncDot: View {
    @Environment(AppServices.self) private var services

    private var label: String {
        guard let updated = services.repository.lastUpdated else { return String(localized: "Not synced yet") }
        return String(localized: "Updated \(VitalsText.time(updated))")
    }

    private var colour: Color { services.repository.lastUpdated == nil ? Theme.textTertiary : Theme.calm }

    var body: some View {
        Circle()
            .fill(colour)
            .frame(width: 8, height: 8)
            .background(Circle().fill(colour.opacity(0.22)).frame(width: 16, height: 16))
            .opacity(services.repository.isLoading ? 0.45 : 1)
            .animation(.smooth, value: services.repository.isLoading)
            .frame(width: 44, height: 44)
            .accessibilityElement()
            .accessibilityLabel(label)
    }
}
