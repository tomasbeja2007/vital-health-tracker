import SwiftUI
import VitalCore

/// Sleep · Recovery · Effort rings. Horizontal, or stacked at accessibility text sizes.
struct TodayRingsRow: View {
    let items: [TodayRingItem]
    var caption: LocalizedStringKey?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Space.m) {
            if typeSize.isAccessibilitySize {
                VStack(spacing: Theme.Space.xl) { rings }
            } else {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        if index > 0 { Spacer(minLength: Theme.Space.s) }
                        TodayRingButton(item: item)
                    }
                }
                .padding(.horizontal, 22)
            }
            if let caption {
                Text(caption)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var rings: some View {
        ForEach(items) { TodayRingButton(item: $0) }
    }
}

/// One tappable ring + label. Navigates by `Route` when the ring has one.
struct TodayRingButton: View {
    let item: TodayRingItem

    var body: some View {
        Group {
            if let route = item.route {
                NavigationLink(value: route) { content }
                    .buttonStyle(.plain)
                    .pressable()
            } else {
                content
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.accessibility)
        .accessibilityAddTraits(item.route == nil ? [] : .isButton)
    }

    private var content: some View {
        VStack(spacing: 10) {
            ring
            ScoreRingLabel(item.title)
        }
        .frame(minWidth: 92, minHeight: 44)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var ring: some View {
        switch item.mode {
        case .value:
            ScoreRing(value: item.value, color: item.color, size: 92, range: item.range, state: .value, showsDisc: true) { centre }
        case .dimmed:
            ScoreRing(value: item.value, color: item.color, size: 92, range: item.range, state: .dimmed, showsDisc: true) { centre }
        case .calibrating:
            ScoreRing(value: item.value, color: item.color, size: 92, state: .calibrating, showsDisc: true) { centre }
        case .ghost:
            ScoreRing(value: 0, color: item.color, size: 92, state: .ghost, showsDisc: true) { centre }
        }
    }

    @ViewBuilder private var centre: some View {
        switch item.centre {
        case .score(let value):
            ScoreValueText(value: value)
        case .nights(let done, let total):
            VStack(spacing: 2) {
                Text(verbatim: "\(done)")
                    .font(.vMetric(22))
                    .foregroundStyle(Theme.textPrimary)
                Text("of \(total) nights")
                    .font(.vLabel)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 64)
        case .dash:
            Text(verbatim: "–")
                .font(.vMetricL)
                .foregroundStyle(Theme.textTertiary)
        }
    }
}
