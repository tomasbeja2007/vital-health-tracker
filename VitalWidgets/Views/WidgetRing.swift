import SwiftUI
import WidgetKit

/// A small full-circle score ring for Home Screen widgets (the app's `ScoreRing` is not in this target).
/// Track at stroke opacity, round-capped arc in the score colour, a soft same-colour glow in full colour.
struct WidgetRing<Center: View>: View {
    let progress: Double?
    let color: Color
    let size: CGFloat
    let lineWidth: CGFloat
    let center: Center
    @Environment(\.widgetRenderingMode) private var renderingMode

    init(progress: Double?, color: Color, size: CGFloat, lineWidth: CGFloat, @ViewBuilder center: () -> Center) {
        self.progress = progress
        self.color = color
        self.size = size
        self.lineWidth = lineWidth
        self.center = center()
    }

    var body: some View {
        ZStack {
            rings
                .rotationEffect(.degrees(-90))
                .padding(lineWidth / 2)
            center
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder private var rings: some View {
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round)
        ZStack {
            Circle().stroke(Theme.stroke, lineWidth: lineWidth)
            if let fraction {
                if renderingMode == .fullColor {
                    Circle().trim(from: 0, to: fraction)
                        .stroke(color.opacity(0.22), style: style)
                        .blur(radius: lineWidth * 0.45)
                }
                Circle().trim(from: 0, to: fraction)
                    .stroke(color, style: style)
                    .widgetAccentable()
            }
        }
    }

    private var fraction: CGFloat? {
        guard let progress, progress > 0 else { return nil }
        return CGFloat(min(progress, 1))
    }
}

/// Condensed bold score with the "%" at 60 % size, e.g. "78%".
struct WidgetScoreText: View {
    let value: Int
    let size: CGFloat

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            Text(value, format: .number)
                .font(.vMetric(size))
            Text(verbatim: "%")
                .font(.vMetric(size * 0.6))
        }
        .foregroundStyle(Theme.textPrimary)
        .contentTransition(.numericText(value: Double(value)))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}

/// Placeholder centre for a ring whose score has not arrived yet.
struct WidgetPendingMark: View {
    let size: CGFloat

    var body: some View {
        Text(verbatim: "–")
            .font(.vMetric(size))
            .foregroundStyle(Theme.textTertiary)
    }
}
