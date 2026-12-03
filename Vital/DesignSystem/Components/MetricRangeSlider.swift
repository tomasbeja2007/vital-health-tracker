import SwiftUI
import VitalCore

/// Read-only range indicator: 4 pt track, personal ("usual") range in the tint at 55 %, a 14 pt knob
/// (near-white ring, tint fill) at today's value, min/max labels under the range ends.
/// Labels splay outwards when the usual range is narrow, so they never collide.
struct MetricRangeSlider: View {
    let range: ClosedRange<Double>
    let usual: ClosedRange<Double>
    let value: Double
    let tint: Color
    let minLabel: String
    let maxLabel: String
    var labelColor: Color = Theme.washText2

    @Environment(\.colorScheme) private var scheme

    init(range: ClosedRange<Double>, usual: ClosedRange<Double>, value: Double, tint: Color,
         minLabel: String, maxLabel: String, labelColor: Color = Theme.washText2) {
        self.range = range
        self.usual = usual
        self.value = value
        self.tint = tint
        self.minLabel = minLabel
        self.maxLabel = maxLabel
        self.labelColor = labelColor
    }

    private func fraction(_ x: Double) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0.5 }
        return min(1, max(0, (x - range.lowerBound) / span))
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let lo = fraction(usual.lowerBound) * width
            let hi = fraction(usual.upperBound) * width
            let knob = fraction(value) * width
            let narrow = (hi - lo) / max(width, 1) < 0.34
            ZStack(alignment: .topLeading) {
                Capsule().fill(Theme.stroke)
                    .frame(width: width, height: 4)
                    .offset(y: 7)
                Capsule().fill(tint.opacity(0.55))
                    .frame(width: max(4, hi - lo), height: 4)
                    .offset(x: lo, y: 7)
                Circle().fill(tint)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().strokeBorder(GlassPalette(scheme: scheme).paper, lineWidth: 3).padding(-3))
                    .shadow(color: Theme.deepNight.opacity(0.25), radius: 4, y: 2)
                    .offset(x: knob - 7, y: 2)
                label(minLabel, x: lo, alignment: narrow ? .trailing : .center, nudge: narrow ? 4 : 0)
                label(maxLabel, x: hi, alignment: narrow ? .leading : .center, nudge: narrow ? -4 : 0)
            }
        }
        .frame(height: 34)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Usual range \(minLabel) to \(maxLabel)"))
        .accessibilityValue(Text(value, format: .number.precision(.fractionLength(0...1))))
    }

    /// A label anchored at `x`: centred on it, or ending / starting there (splayed).
    private func label(_ text: String, x: CGFloat, alignment: Alignment, nudge: CGFloat) -> some View {
        let boxWidth: CGFloat = 80
        let originX: CGFloat
        switch alignment {
        case .trailing: originX = x + nudge - boxWidth
        case .leading: originX = x + nudge
        default: originX = x - boxWidth / 2
        }
        return Text(verbatim: text)
            .font(.system(size: 11, weight: .medium).monospacedDigit())
            .foregroundStyle(labelColor)
            .lineLimit(1)
            .fixedSize()
            .frame(width: boxWidth, alignment: alignment)
            .offset(x: originX, y: 21)
    }
}

#Preview("Dark") {
    VStack(spacing: 24) {
        MetricRangeSlider(range: 30...80, usual: 44...66, value: 62, tint: Theme.tint(.hrv), minLabel: "44", maxLabel: "66")
        MetricRangeSlider(range: 12...17, usual: 13.9...15.3, value: 14.6, tint: Theme.tint(.respiratoryRate),
                          minLabel: "13.9", maxLabel: "15.3")
    }
    .frame(width: 132)
    .designPreview(.dark)
}

#Preview("Light") {
    MetricRangeSlider(range: 44...66, usual: 50...58, value: 61, tint: Theme.tint(.restingHeartRate), minLabel: "50", maxLabel: "58")
        .frame(width: 132)
        .designPreview(.light)
}
