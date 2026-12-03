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
