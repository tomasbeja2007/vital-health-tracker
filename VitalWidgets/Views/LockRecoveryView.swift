import SwiftUI
import WidgetKit

/// accessoryCircular: an open (270°) Recovery gauge with the score in the middle.
/// Lock Screen widgets are drawn by the system in vibrant/accented modes, so they use
/// hierarchical styles (.primary/.tertiary) rather than app colour tokens.
struct LockRecoveryView: View {
    let entry: SnapshotEntry

    var body: some View {
        content
            .containerBackground(for: .widget) { AccessoryWidgetBackground() }
    }

    @ViewBuilder private var content: some View {
        if let score = entry.recovery {
            LockGauge(fraction: Double(score) / 100) {
                Text(score, format: .number)
                    .font(.system(.title3, weight: .bold).width(.condensed))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(score)))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Recovery \(score) percent"))
        } else {
            LockGauge(fraction: 0) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(.body, weight: .semibold))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Open \(Brand.name) to see today's scores."))
        }
    }
}

private struct LockGauge<Center: View>: View {
    let fraction: Double
    let center: Center

    private let sweep: CGFloat = 0.75
    private let lineWidth: CGFloat = 5

    init(fraction: Double, @ViewBuilder center: () -> Center) {
        self.fraction = fraction
        self.center = center()
    }

    private var filled: CGFloat { sweep * CGFloat(min(max(fraction, 0), 1)) }

    var body: some View {
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        ZStack {
            ZStack {
                Circle().trim(from: 0, to: sweep)
                    .stroke(.tertiary, style: style)
                if filled > 0 {
                    Circle().trim(from: 0, to: filled)
                        .stroke(.primary, style: style)
                        .widgetAccentable()
                }
            }
            .rotationEffect(.degrees(135))
            .padding(lineWidth / 2 + 4)
            center
                .foregroundStyle(.primary)
        }
    }
}

#Preview("Recovery", as: .accessoryCircular) {
    LockRecoveryWidget()
} timeline: {
    SnapshotEntry.thriving
    SnapshotEntry.low
    SnapshotEntry.empty
}
