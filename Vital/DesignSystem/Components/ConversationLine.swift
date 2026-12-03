import SwiftUI

/// One onboarding line in serif. The current line is 29 pt; once answered it shrinks to 22 pt,
/// fades to 35 %, blurs 2 pt and slides up — animated with `.vLine` (no motion under Reduce Motion).
struct ConversationLine: View {
    let text: LocalizedStringKey
    let isPast: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(_ text: LocalizedStringKey, isPast: Bool) {
        self.text = text
        self.isPast = isPast
    }

    var body: some View {
        Text(text)
            .font(isPast ? .vSerif(22) : .vDisplay)
            .foregroundStyle(Theme.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(isPast ? 0.35 : 1)
            .blur(radius: isPast ? 2 : 0)
            .offset(y: isPast && !reduceMotion ? -4 : 0)
            .animation(reduceMotion ? nil : .vLine, value: isPast)
            .accessibilityHidden(isPast)
    }
}

/// Large figure that rolls digit by digit (numeric content transition), optionally in the orb gradient.
struct RollingNumber: View {
    let value: Int
    let font: Font
    let gradient: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(value: Int, font: Font, gradient: Bool = true) {
        self.value = value
        self.font = font
        self.gradient = gradient
    }

    var body: some View {
        Text(value, format: .number)
            .font(font)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(style)
            .contentTransition(.numericText(value: Double(value)))
            .animation(reduceMotion ? nil : .vRing, value: value)
    }

    private var style: AnyShapeStyle {
        if gradient {
            return AnyShapeStyle(LinearGradient(colors: [Theme.orbTeal, Theme.orbLavender, Theme.orbPeach],
                                                startPoint: .leading, endPoint: .trailing))
        }
        return AnyShapeStyle(Theme.textPrimary)
    }
}

private struct RollingPreview: View {
    @State private var steps = 21_000_000
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ConversationLine("What should we call you?", isPast: true)
            ConversationLine("What would you like to understand better?", isPast: false)
            RollingNumber(value: steps, font: .vMetric(48))
                .onTapGesture { steps += 12_486 }
            RollingNumber(value: 84, font: .vMetricXL, gradient: false)
        }
    }
}

#Preview("Dark") {
    RollingPreview().designPreview(.dark)
}

#Preview("Light") {
    RollingPreview().designPreview(.light)
}
