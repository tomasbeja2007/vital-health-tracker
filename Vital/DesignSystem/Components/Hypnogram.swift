import SwiftUI
import VitalCore

/// Stepped sleep-stage lanes (Awake top → Deep bottom) in stage colours, thin connectors between
/// stages, lane labels on the left and a sparse hour axis (start, a few even hours, end).
struct Hypnogram: View {
    let segments: [SleepStageSegment]
    let start: Date
    let end: Date
    var chartHeight: CGFloat = 132

    init(segments: [SleepStageSegment], start: Date, end: Date, chartHeight: CGFloat = 132) {
        self.segments = segments
        self.start = start
        self.end = end
        self.chartHeight = chartHeight
    }

    private static let lanes: [(SleepStage, LocalizedStringKey)] = [(.awake, "Awake"), (.rem, "REM"), (.core, "Core"), (.deep, "Deep")]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                laneLabels
                chart
            }
            HypnogramAxis(start: start, end: end)
                .padding(.leading, laneLabelWidth + 10)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Sleep stages"))
        .accessibilityValue(Text(verbatim: summary))
    }

    private var laneLabelWidth: CGFloat { 40 }

    private var laneLabels: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Self.lanes.indices, id: \.self) { index in
                Text(Self.lanes[index].1)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: laneLabelWidth, height: chartHeight / 4, alignment: .leading)
            }
        }
    }

    private var chart: some View {
        let bars = HypnogramLayout.bars(segments: segments, start: start, end: end)
        let colors = Self.lanes.map { Theme.color(for: $0.0) }
        let guideColor = Theme.stroke
        let connectorColor = Theme.textTertiary.opacity(0.5)
        return Canvas { context, size in
            HypnogramLayout.draw(&context, size: size, bars: bars, colors: colors,
                                 guide: guideColor, connector: connectorColor)
        }
        .frame(height: chartHeight)
        .frame(maxWidth: .infinity)
    }

    private var summary: String {
        let names: [(SleepStage, String)] = [(.deep, String(localized: "Deep")), (.rem, String(localized: "REM")),
                                              (.core, String(localized: "Core")), (.awake, String(localized: "Awake"))]
        return names.map { stage, name in
            let lane = HypnogramLayout.lane(for: stage)
            let minutes = segments.filter { HypnogramLayout.lane(for: $0.stage) == lane }
                .reduce(0) { $0 + $1.minutes }
            return "\(name) \(VitalFormat.duration(minutes: minutes))"
        }
        .joined(separator: ", ")
    }
}
