import SwiftUI
import VitalCore

/// Five heart-rate zone rows: "ZONE 1" + bpm bounds, a 12 pt capsule bar (calm ramp teal → blue →
/// violet → peach → coral, scaled to the largest zone), minutes right-aligned. Bars grow in once.
struct ZoneBars: View {
    let minutes: [Int: Double]
    let bounds: [Int: ClosedRange<Int>]

    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(minutes: [Int: Double], bounds: [Int: ClosedRange<Int>]) {
        self.minutes = minutes
        self.bounds = bounds
    }

    static func color(forZone zone: Int) -> Color {
        switch zone {
        case 1: Theme.calm
        case 2: Theme.effort
        case 3: Theme.stageREM
        case 4: Theme.tint(.wristTemperature)
        default: Theme.low
        }
    }

    private var largest: Double { max(1, minutes.values.max() ?? 1) }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(1...5, id: \.self) { zone in
                row(zone)
            }
        }
        .onAppear {
            if reduceMotion { appeared = true } else { withAnimation(.vRing) { appeared = true } }
        }
    }

    private func row(_ zone: Int) -> some View {
        let value = minutes[zone] ?? 0
        let fraction = appeared ? value / largest : 0
        let rounded = Int(value.rounded())
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Zone \(zone)")
                    .vLabelStyle()
                    .foregroundStyle(Theme.textPrimary)
                if let range = bounds[zone] {
                    Text(verbatim: "\(range.lowerBound)–\(range.upperBound)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .fixedSize()
            .frame(minWidth: 54, alignment: .leading)
            Capsule(style: .continuous)
                .fill(Theme.stroke)
                .frame(height: 12)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule(style: .continuous)
                            .fill(Self.color(forZone: zone))
                            .frame(width: value > 0 ? max(12, proxy.size.width * fraction) : 0)
                    }
                }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(verbatim: String(rounded)).font(.vMetric(16)).foregroundStyle(Theme.textPrimary)
                Text("min").font(.caption.weight(.medium)).foregroundStyle(Theme.textSecondary)
            }
            .fixedSize()
            .frame(minWidth: 56, alignment: .trailing)
        }
        .padding(.vertical, 7)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Zone \(zone)"))
        .accessibilityValue(Text("\(rounded) minutes"))
    }
}

/// Minimal trend line: 1.6 pt line in the tint, today's dot with a halo, no axes.
struct SparkLine: View {
    let values: [Double]
    let tint: Color
    let highlightLast: Bool
    var height: CGFloat = 34

    init(values: [Double], tint: Color, highlightLast: Bool = true, height: CGFloat = 34) {
        self.values = values
        self.tint = tint
        self.highlightLast = highlightLast
        self.height = height
    }

    var body: some View {
        let values = values
        let tint = tint
        let highlightLast = highlightLast
        Canvas { context, size in
            SparkLineRenderer.draw(&context, size: size, values: values, tint: tint, highlightLast: highlightLast)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

nonisolated enum SparkLineRenderer {
    static func draw(_ context: inout GraphicsContext, size: CGSize, values: [Double], tint: Color, highlightLast: Bool) {
        guard values.count > 1, let low = values.min(), let high = values.max() else { return }
        let pad = 5.0
        let span = high - low == 0 ? 1 : high - low
        let points = values.enumerated().map { index, value in
            CGPoint(x: pad + Double(index) * (size.width - 2 * pad) / Double(values.count - 1),
                    y: size.height - pad - (value - low) / span * (size.height - 2 * pad))
        }
        var path = Path()
        path.addLines(points)
        context.stroke(path, with: .color(tint.opacity(0.9)),
                       style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        guard highlightLast, let last = points.last else { return }
        context.fill(Path(ellipseIn: CGRect(x: last.x - 7, y: last.y - 7, width: 14, height: 14)), with: .color(tint.opacity(0.18)))
        context.fill(Path(ellipseIn: CGRect(x: last.x - 3.4, y: last.y - 3.4, width: 6.8, height: 6.8)), with: .color(tint))
    }
}

#Preview("Dark") {
    VStack(spacing: 24) {
        ZoneBars(minutes: DesignSamples.zoneMinutes, bounds: DesignSamples.zoneBounds)
        SparkLine(values: DesignSamples.hrvWeek, tint: Theme.tint(.hrv)).frame(width: 136)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    VStack(spacing: 24) {
        ZoneBars(minutes: DesignSamples.zoneMinutes, bounds: DesignSamples.zoneBounds)
        SparkLine(values: DesignSamples.restingWeek, tint: Theme.tint(.restingHeartRate)).frame(width: 136)
    }
    .designPreview(.light)
}
