import SwiftUI
import Charts
import VitalCore

/// 14 days: Effort as a blue line with dots, Recovery as band-coloured dots, one 0–100 % axis,
/// labels on the last point only.
struct EffortRecoveryChart: View {
    nonisolated struct Point: Identifiable, Sendable {
        var day: Date
        var value: Int
        var id: Date { day }
    }

    let effort: [Point]
    let recovery: [Point]

    init(history: [DailyScores]) {
        effort = history.compactMap { s in s.effort.map { Point(day: s.day, value: $0) } }
        recovery = history.compactMap { s in s.recovery.map { Point(day: s.day, value: $0) } }
    }

    private var axisDates: [Date] {
        let days = effort.isEmpty ? recovery.map(\.day) : effort.map(\.day)
        guard let first = days.first, let last = days.last else { return [] }
        return [first, days[days.count / 2], last]
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                chart.frame(height: 170)
                DetailDivider()
                legend
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Effort and recovery, last 14 days"))
    }

    private var chart: some View {
        Chart {
            ForEach(effort) { p in
                LineMark(x: .value("Day", p.day, unit: .day), y: .value("Effort", p.value))
                    .foregroundStyle(Theme.effort)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                PointMark(x: .value("Day", p.day, unit: .day), y: .value("Effort", p.value))
                    .foregroundStyle(Theme.effort)
                    .symbolSize(30)
            }
            ForEach(recovery) { p in
                PointMark(x: .value("Day", p.day, unit: .day), y: .value("Recovery", p.value))
                    .foregroundStyle(Theme.fill(for: Band(score: p.value)))
                    .symbolSize(44)
            }
            if let last = effort.last {
                PointMark(x: .value("Day", last.day, unit: .day), y: .value("Effort", last.value))
                    .foregroundStyle(Theme.effort)
                    .symbolSize(30)
                    .annotation(position: .bottom, spacing: 4) {
                        Text(verbatim: "\(last.value)%").font(.vLabel).foregroundStyle(Theme.effort)
                    }
            }
            if let last = recovery.last {
                PointMark(x: .value("Day", last.day, unit: .day), y: .value("Recovery", last.value))
                    .foregroundStyle(Theme.fill(for: Band(score: last.value)))
                    .symbolSize(44)
                    .annotation(position: .top, spacing: 4) {
                        Text(verbatim: "\(last.value)%").font(.vLabel)
                            .foregroundStyle(Theme.color(for: Band(score: last.value)))
                    }
            }
        }
        .chartYScale(domain: 0...100)
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, 50, 100]) { value in
                AxisGridLine().foregroundStyle(Theme.stroke)
                AxisValueLabel {
                    if let v = value.as(Int.self) {
                        Text(verbatim: "\(v)%").font(.vCaption).foregroundStyle(Theme.textTertiary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: axisDates) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    .font(.vCaption)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Circle().fill(Theme.effort).frame(width: 8, height: 8)
                Text("Effort")
            }
            HStack(spacing: 6) {
                HStack(spacing: -3) {
                    ForEach(Band.allCases, id: \.self) { band in
                        Circle().fill(Theme.fill(for: band)).frame(width: 8, height: 8)
                    }
                }
                Text("Recovery by band")
            }
        }
        .font(.vCaption)
        .foregroundStyle(Theme.textSecondary)
    }
}
