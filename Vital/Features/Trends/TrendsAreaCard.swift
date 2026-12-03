import SwiftUI
import VitalCore

/// Sleep health / Heart health / Activity: status word, small ring, 30-day · 60-day · baseline bars, one supporting line.
struct TrendsAreaCard: View {
    let area: AreaScore

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .caption) private var labelWidth: CGFloat = 112

    private var title: String {
        switch area.kind {
        case .sleepHealth: String(localized: "Sleep health")
        case .heartHealth: String(localized: "Heart health")
        case .activity: String(localized: "Activity")
        }
    }

    private var tint: Color {
        switch area.kind {
        case .sleepHealth: Theme.sleep
        case .heartHealth: Theme.tint(.restingHeartRate)
        case .activity: Theme.effort
        }
    }

    /// Looking good when the area is Thriving, or Steady and holding at or above its own baseline.
    private var looksGood: Bool {
        area.band == .thriving || (area.band == .steady && area.avg30 >= area.baseline)
    }

    private var statusKey: LocalizedStringKey { looksGood ? "Looking good" : "Needs care" }
    private var statusText: String { looksGood ? String(localized: "Looking good") : String(localized: "Needs care") }
    private var accessibilitySummary: String {
        let avg30 = "\(area.avg30)%", avg60 = "\(area.avg60)%", base = "\(area.baseline)%"
        return String(localized: "\(title), \(statusText). 30-day average \(avg30), 60-day average \(avg60), baseline \(base). \(area.supportingText)")
    }

    private var statusColour: Color { looksGood ? Theme.thriving : Theme.low }

    private var bars: [(label: LocalizedStringKey, value: Int, fill: Color)] {
        [(label: "30-day average", value: area.avg30, fill: tint),
         (label: "60-day average", value: area.avg60, fill: tint.opacity(0.6)),
         (label: "Baseline", value: area.baseline, fill: Theme.textTertiary)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            header
            VStack(alignment: .leading, spacing: 10) {
                ForEach(bars.indices, id: \.self) { index in
                    barRow(bars[index])
                }
            }
            Text(area.supportingText)
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Space.l)
        .glassCard(radius: Theme.Radius.card)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilitySummary))
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.vTitle)
                    .foregroundStyle(Theme.textPrimary)
                Text(statusKey)
                    .vLabelStyle()
                    .foregroundStyle(statusColour)
            }
            Spacer(minLength: Theme.Space.s)
            ScoreRing(value: Double(area.avg30), color: tint, size: 48, lineWidth: 5) {
                ScoreValueText(value: area.avg30, unit: "%", font: .vMetric(15))
            }
        }
    }

    @ViewBuilder
    private func barRow(_ bar: (label: LocalizedStringKey, value: Int, fill: Color)) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                HStack { label(bar.label); Spacer(minLength: Theme.Space.s); valueText(bar.value) }
                track(bar.value, fill: bar.fill)
            }
        } else {
            HStack(spacing: 10) {
                label(bar.label)
                    .frame(width: labelWidth, alignment: .leading)
                track(bar.value, fill: bar.fill)
                valueText(bar.value)
                    .frame(minWidth: 40, alignment: .trailing)
            }
        }
    }

    private func label(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.vCaption)
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func valueText(_ value: Int) -> some View {
        Text(verbatim: "\(value)%")
            .font(.vMetric(15))
            .foregroundStyle(Theme.textPrimary)
            .fixedSize()
    }

    private func track(_ value: Int, fill: Color) -> some View {
        Capsule()
            .fill(Theme.stroke)
            .frame(height: 6)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(fill)
                        .frame(width: proxy.size.width * CGFloat(min(max(value, 0), 100)) / 100)
                }
            }
            .frame(maxWidth: .infinity)
    }
}
