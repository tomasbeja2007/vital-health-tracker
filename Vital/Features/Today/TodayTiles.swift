import SwiftUI
import VitalCore

/// Health Monitor + Stress tiles side by side (Stress hidden when there is no reading).
struct TodayTiles: View {
    let report: DailyReport
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Space.m))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Space.m))
        layout {
            NavigationLink(value: Route.healthMonitor(report.day)) {
                TodayMonitorTile(result: report.healthMonitor)
            }
            .pressable()
            if let stress = report.stress {
                TodayStressTile(stress: stress, isToday: Calendar.current.isDateInToday(report.day))
            }
        }
    }
}

struct TodayMonitorTile: View {
    let result: HealthMonitorResult

    private var caption: String {
        let outside = result.total - result.withinCount
        if result.total == 0 { return String(localized: "Waiting for your vitals") }
        if outside == 0 { return String(localized: "Within range") }
        return String(localized: "\(outside) outside your usual range")
    }

    var body: some View {
        GlassCard(radius: Theme.Radius.tile) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Health monitor").vLabelStyle().foregroundStyle(Theme.textSecondary)
                Text(verbatim: "\(result.withinCount)/\(result.total)")
                    .font(.vMetricM)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.top, 14)
                Text(caption)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Theme.Space.xs)
                HStack(spacing: 6) {
                    ForEach(result.items) { item in
                        TodayCheckDot(isWithin: item.isWithin)
                    }
                }
                .padding(.top, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Health monitor, \(result.withinCount) of \(result.total) vitals within your usual range"))
        .accessibilityAddTraits(.isButton)
    }
}

struct TodayCheckDot: View {
    let isWithin: Bool

    var body: some View {
        let color = isWithin ? Theme.thriving : Theme.steady
        Image(systemName: isWithin ? "checkmark" : "exclamationmark")
            .font(.vLabel)
            .imageScale(.small)
            .foregroundStyle(color)
            .frame(width: 18, height: 18)
            .background(color.opacity(0.2), in: Circle())
    }
}

struct TodayStressTile: View {
    let stress: StressResult
    let isToday: Bool

    private var slots: [Color?] {
        let colors: [Color?] = stress.readings.suffix(12).map { Theme.color(for: $0.level) }
        return colors + Array(repeating: nil, count: max(0, 12 - colors.count))
    }

    private var firstReadingTime: String {
        TodayFormat.time(stress.readings.suffix(12).first?.hourStart ?? stress.lastReading)
    }

    var body: some View {
        GlassCard(radius: Theme.Radius.tile) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Stress").vLabelStyle().foregroundStyle(Theme.textSecondary)
                Text(TodayCopy.stress(stress.current).uppercased())
                    .font(.vMetricM)
                    .foregroundStyle(Theme.color(for: stress.current))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                Text("Last reading \(TodayFormat.time(stress.lastReading))")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.top, Theme.Space.xs)
                HStack(spacing: 2) {
                    ForEach(Array(slots.enumerated()), id: \.offset) { _, color in
                        Capsule(style: .continuous)
                            .fill(color ?? Theme.stroke)
                            .frame(height: 6)
                    }
                }
                .padding(.top, 10)
                HStack {
                    Text(verbatim: firstReadingTime)
                    Spacer()
                    if isToday { Text("Now") } else { Text("Last reading") }
                }
                .font(.vCaption)
                .foregroundStyle(Theme.textTertiary)
                .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Stress, \(TodayCopy.stress(stress.current)), last reading \(TodayFormat.time(stress.lastReading))"))
    }
}
