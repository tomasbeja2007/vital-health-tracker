import SwiftUI
import VitalCore

/// A metric against its baseline: icon chip, uppercase label, "30-day: 54 ms" caption;
/// condensed value + unit on the right with an optional delta arrow in a band colour.
/// Stack rows with `Hairline()` between them.
struct BaselineRow: View {
    struct Delta: Hashable {
        enum Direction: Hashable, Sendable { case up, down, flat }
        var text: String
        var direction: Direction
        var color: Color

        init(text: String, direction: Direction, color: Color) {
            self.text = text
            self.direction = direction
            self.color = color
        }

        var symbolName: String {
            switch direction {
            case .up: "arrow.up"
            case .down: "arrow.down"
            case .flat: "arrow.right"
            }
        }
    }

    let icon: String
    let tint: Color
    let label: LocalizedStringKey
    let baselineText: String
    let value: String
    let unit: String
    let delta: Delta?

    init(icon: String, tint: Color, label: LocalizedStringKey, baselineText: String, value: String, unit: String,
         delta: Delta?) {
        self.icon = icon
        self.tint = tint
        self.label = label
        self.baselineText = baselineText
        self.value = value
        self.unit = unit
        self.delta = delta
    }

    var body: some View {
        HStack(spacing: 12) {
            IconChip(systemName: icon, tint: tint)
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .vLabelStyle()
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: baselineText)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: value)
                        .font(.vMetric(22))
                        .foregroundStyle(Theme.textPrimary)
                    Text(verbatim: unit)
                        .font(.vCaption)
                        .foregroundStyle(Theme.textSecondary)
                }
                .fixedSize()
                if let delta {
                    HStack(spacing: 2) {
                        Image(systemName: delta.symbolName)
                            .font(.system(size: 10, weight: .medium))
                        Text(verbatim: delta.text)
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(delta.color)
                    .fixedSize()
                }
            }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Dark") {
    VStack(spacing: 0) {
        BaselineRow(icon: "waveform.path.ecg", tint: Theme.ink(.hrv), label: "HRV", baselineText: "30-day: 54 ms",
                    value: "62", unit: "ms", delta: .init(text: "8 above", direction: .up, color: Theme.thriving))
        Hairline()
        BaselineRow(icon: "heart", tint: Theme.ink(.restingHeartRate), label: "Resting heart rate",
                    baselineText: "30-day: 55 bpm", value: "52", unit: "bpm",
                    delta: .init(text: "3 below", direction: .down, color: Theme.thriving))
    }
    .padding(.horizontal, 16)
    .glassCard()
    .designPreview(.dark)
}

#Preview("Light") {
    BaselineRow(icon: "lungs", tint: Theme.ink(.respiratoryRate), label: "Respiratory rate", baselineText: "30-day: 14.5",
                value: "14.6", unit: "br/min", delta: .init(text: "Steady", direction: .flat, color: Theme.textSecondary))
        .padding(.horizontal, 16)
        .glassCard()
        .designPreview(.light)
}
