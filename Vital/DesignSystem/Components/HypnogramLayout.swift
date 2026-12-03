import SwiftUI
import VitalCore

/// Bar geometry for the hypnogram. Pure maths, usable from the Canvas renderer.
nonisolated enum HypnogramLayout {
    nonisolated struct Bar: Sendable {
        var lane: Int
        var from: Double
        var to: Double
    }

    static func lane(for stage: SleepStage) -> Int? {
        switch stage {
        case .awake: 0
        case .rem: 1
        case .core, .asleepUnspecified: 2
        case .deep: 3
        case .inBed: nil
        }
    }

    static func bars(segments: [SleepStageSegment], start: Date, end: Date) -> [Bar] {
        let total = end.timeIntervalSince(start)
        guard total > 0 else { return [] }
        return segments.sorted { $0.start < $1.start }.compactMap { segment in
            guard let laneIndex = Self.lane(for: segment.stage) else { return nil }
            let from = min(1, max(0, segment.start.timeIntervalSince(start) / total))
            let to = min(1, max(0, segment.end.timeIntervalSince(start) / total))
            return to > from ? Bar(lane: laneIndex, from: from, to: to) : nil
        }
    }

    static func draw(_ context: inout GraphicsContext, size: CGSize, bars: [Bar], colors: [Color],
                     guide: Color, connector: Color) {
        let laneHeight = size.height / 4
        for lane in 0..<4 {
            let y = Double(lane) * laneHeight + laneHeight / 2
            var line = Path()
            line.move(to: CGPoint(x: 0, y: y))
            line.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(line, with: .color(guide), lineWidth: 1)
        }
        var previous: Bar?
        for bar in bars {
            let x0 = bar.from * size.width
            let x1 = bar.to * size.width
            if let previous, previous.lane != bar.lane {
                let y0 = Double(previous.lane) * laneHeight + laneHeight / 2
                let y1 = Double(bar.lane) * laneHeight + laneHeight / 2
                var step = Path()
                step.move(to: CGPoint(x: x0, y: min(y0, y1)))
                step.addLine(to: CGPoint(x: x0, y: max(y0, y1)))
                context.stroke(step, with: .color(connector), lineWidth: 1)
            }
            let rect = CGRect(x: x0, y: Double(bar.lane) * laneHeight + laneHeight * 0.18,
                              width: max(2, x1 - x0), height: laneHeight * 0.64)
            let color = bar.lane < colors.count ? colors[bar.lane] : connector
            context.fill(Path(roundedRect: rect, cornerRadius: 3, style: .continuous), with: .color(color))
            previous = bar
        }
    }
}

/// Start and end times plus up to three interior even hours that do not crowd the ends.
struct HypnogramAxis: View {
    let start: Date
    let end: Date

    private var interiorHours: [Date] {
        let calendar = Calendar.current
        let total = end.timeIntervalSince(start)
        guard total > 0,
              var hour = calendar.nextDate(after: start, matching: DateComponents(minute: 0), matchingPolicy: .nextTime)
        else { return [] }
        var result: [Date] = []
        while hour < end, result.count < 6 {
            let fraction = hour.timeIntervalSince(start) / total
            let isOddHour = calendar.component(.hour, from: hour) % 2 == 1
            if isOddHour, fraction > 0.14, fraction < 0.86 { result.append(hour) }
            guard let next = calendar.date(byAdding: .hour, value: 1, to: hour) else { break }
            hour = next
        }
        return Array(result.prefix(3))
    }

    var body: some View {
        GeometryReader { proxy in
            let total = max(1, end.timeIntervalSince(start))
            ZStack(alignment: .topLeading) {
                label(start).frame(maxWidth: .infinity, alignment: .leading)
                label(end).frame(maxWidth: .infinity, alignment: .trailing)
                ForEach(interiorHours, id: \.self) { hour in
                    label(hour)
                        .position(x: proxy.size.width * hour.timeIntervalSince(start) / total, y: 6)
                }
            }
        }
        .frame(height: 14)
    }

    private func label(_ date: Date) -> some View {
        Text(date, format: .dateTime.hour().minute())
            .font(.caption2.weight(.medium).monospacedDigit())
            .foregroundStyle(Theme.textTertiary)
            .fixedSize()
    }
}
