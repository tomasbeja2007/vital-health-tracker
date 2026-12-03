import SwiftUI

/// "84%": condensed bold digits with the unit at 60 % size, baseline-aligned.
/// Colour follows the caller's `foregroundStyle` (ink over Light scenes, white over Dark ones).
struct ScoreValueText: View {
    let value: Int
    let unit: String
    let font: Font
    private let unitSize: CGFloat

    init(value: Int, unit: String = "%", font: Font = .vMetricL) {
        self.value = value
        self.unit = unit
        self.font = font
        self.unitSize = Self.unitSize(for: font)
    }

    /// Explicit size variant (the unit is drawn at 60 % of `size`).
    init(value: Int, unit: String = "%", size: CGFloat) {
        self.value = value
        self.unit = unit
        self.font = .vMetric(size)
        self.unitSize = (size * 0.6).rounded()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            Text(verbatim: String(value))
                .font(font)
                .contentTransition(.numericText(value: Double(value)))
            if !unit.isEmpty {
                Text(verbatim: unit)
                    .font(.vMetric(unitSize))
            }
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    private static func unitSize(for font: Font) -> CGFloat {
        let base: CGFloat
        switch font {
        case .vMetricXL: base = 55
        case .vMetricL: base = 38
        case .vMetricM: base = 24
        case .vVitalNumber: base = 48
        default: base = 38
        }
        return (base * 0.6).rounded()
    }
}

/// "SLEEP ›": uppercase tracked label with a small chevron. Colour follows the caller.
struct ScoreRingLabel: View {
    let title: LocalizedStringKey
    var showsChevron: Bool = true

    init(_ title: LocalizedStringKey, showsChevron: Bool = true) {
        self.title = title
        self.showsChevron = showsChevron
    }

    var body: some View {
        HStack(spacing: 2) {
            Text(title)
                .vLabelStyle()
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .medium))
                    .opacity(0.8)
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview("Dark") {
    VStack(spacing: 16) {
        ScoreValueText(value: 84)
        ScoreValueText(value: 62, font: .vMetricXL)
        ScoreRingLabel("Recovery")
    }
    .foregroundStyle(Theme.textPrimary)
    .designPreview(.dark)
}

#Preview("Light") {
    VStack(spacing: 16) {
        ScoreValueText(value: 78)
        ScoreValueText(value: 9, unit: "", font: .vMetricM)
        ScoreRingLabel("Effort")
    }
    .foregroundStyle(Theme.textPrimary)
    .designPreview(.light)
}
