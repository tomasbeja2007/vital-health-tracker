import SwiftUI
import VitalCore

/// Read-only sleep planner: suggested bedtime, usual wake, and a time-in-bed bar with the window hatched.
struct SleepTonightCard: View {
    let suggestion: BedtimeSuggestion
    let day: Date

    private var calendar: Calendar { .current }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.l) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: Theme.Space.m) { columns }
                    VStack(alignment: .leading, spacing: Theme.Space.m) { columns }
                }
                SleepWindowBar(startMinutes: suggestion.bedtimeMinutes, endMinutes: suggestion.usualWakeMinutes, day: day)
                Text("\(TodayFormat.duration(Double(suggestion.needMinutes))) of sleep need plus 15 minutes to fall asleep, counted back from your usual wake.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder private var columns: some View {
        column("Suggested bedtime", suggestion.bedtimeMinutes, color: Theme.sleep)
        column("Your usual wake", suggestion.usualWakeMinutes, color: Theme.textPrimary)
    }

    private func column(_ title: LocalizedStringKey, _ minutes: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.vCaption).foregroundStyle(Theme.textSecondary)
            Text(TodayFormat.time(minutes: minutes, on: day, calendar: calendar))
                .font(.vMetricL)
                .foregroundStyle(color)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// 21:00 → 09:00 track with the recommended window hatched in lavender.
struct SleepWindowBar: View {
    let startMinutes: Int
    let endMinutes: Int
    let day: Date

    private static let axisStart = 21 * 60
    private static let span = 12.0 * 60

    /// Fraction along the 21:00 → 09:00 axis, clamped to the track (times before 21:00 pin to the start).
    private func fraction(_ minutes: Int) -> CGFloat {
        let shifted = ((minutes - Self.axisStart) % 1440 + 1440) % 1440
        if Double(shifted) > Self.span + (1440 - Self.span) / 2 { return 0 }
        return CGFloat(min(Double(shifted), Self.span) / Self.span)
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                let w = proxy.size.width
                let x0 = fraction(startMinutes) * w
                let x1 = max(fraction(endMinutes) * w, x0 + 8)
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous).fill(Theme.stroke)
                    SleepHatch()
                        .frame(width: x1 - x0)
                        .clipShape(Capsule(style: .continuous))
                        .overlay(Capsule(style: .continuous).strokeBorder(Theme.sleep.opacity(0.6), lineWidth: 1))
                        .offset(x: x0)
                }
            }
            .frame(height: 20)
            HStack {
                Text(axisLabel(Self.axisStart))
                Spacer()
                Text(axisLabel(3 * 60))
                Spacer()
                Text(axisLabel(9 * 60))
            }
            .font(.vCaption)
            .foregroundStyle(Theme.textTertiary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Recommended time in bed from \(axisLabel(startMinutes)) to \(axisLabel(endMinutes))"))
    }

    private func axisLabel(_ minutes: Int) -> String {
        TodayFormat.time(minutes: minutes, on: day, calendar: .current)
    }
}

/// Diagonal hatch on a faint lavender fill.
struct SleepHatch: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.sleep.opacity(0.14)))
            var path = Path()
            var x: CGFloat = -size.height
            while x < size.width + size.height {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
                x += 6
            }
            context.stroke(path, with: .color(Theme.sleep.opacity(0.55)), lineWidth: 2)
        }
    }
}
