import SwiftUI
import Charts
import VitalCore

/// 30 Recovery bars coloured by band, dashed average line, scrubbable tooltip pill.
struct RecoveryHistoryChart: View {
    nonisolated struct Bar: Identifiable, Sendable {
        var day: Date
        var score: Int
        var band: Band
        var id: Date { day }
    }

    let bars: [Bar]
    let day: Date
    let average: Int?
    @State private var selected: Date?

    init(history: [DailyScores], day: Date, average: Int?) {
        self.bars = history.compactMap { s in s.recovery.map { Bar(day: s.day, score: $0, band: Band(score: $0)) } }
        self.day = day
        self.average = average
    }

    private var calendar: Calendar { .current }
    private var focus: Bar? {
        let target = selected ?? day
        return bars.first { calendar.isDate($0.day, inSameDayAs: target) } ?? (selected == nil ? bars.last : nil)
    }
    private var axisDates: [Date] {
        guard let first = bars.first?.day, let last = bars.last?.day else { return [] }
        let middle = bars[bars.count / 2].day
        return [first, middle, last]
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                DetailBandLegend(average: average)
                chart
                    .frame(height: 170)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Recovery, last 30 days"))
    }

    private var chart: some View {
        let focusID = focus?.id
        return Chart {
            ForEach(bars) { bar in
                if bar.id == focusID {
                    // One mark per day: a second BarMark at the same x would stack on top of the first.
                    BarMark(x: .value("Day", bar.day, unit: .day), y: .value("Recovery", bar.score))
                        .foregroundStyle(Theme.fill(for: bar.band))
                        .cornerRadius(3)
                        .annotation(position: .top, spacing: 6,
                                    overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                            ChartTooltipPill(tooltip(bar))
                        }
                } else {
                    BarMark(x: .value("Day", bar.day, unit: .day), y: .value("Recovery", bar.score))
                        .foregroundStyle(Theme.fill(for: bar.band))
                        .opacity(0.45)
                        .cornerRadius(3)
                }
            }
            if let average {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Theme.textSecondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
            }
        }
        .chartYScale(domain: 0...100)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: axisDates) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    .font(.vCaption)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .chartXSelection(value: $selected)
    }

    private func tooltip(_ bar: Bar) -> String {
        let when = calendar.isDateInToday(bar.day) ? String(localized: "Today") : TodayFormat.monthDay(bar.day)
        return String(localized: "\(when) · \(bar.score)% \(TodayCopy.band(bar.band))")
    }
}

/// Thriving · Steady · Low dots, plus the dashed average when there is one.
struct DetailBandLegend: View {
    let average: Int?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) { items }
            VStack(alignment: .leading, spacing: 6) { items }
        }
        .font(.vCaption)
        .foregroundStyle(Theme.textSecondary)
    }

    @ViewBuilder private var items: some View {
        ForEach(Band.allCases, id: \.self) { band in
            HStack(spacing: 6) {
                Circle().fill(Theme.fill(for: band)).frame(width: 8, height: 8)
                Text(TodayCopy.band(band))
            }
        }
        if let average {
            HStack(spacing: 6) {
                DetailDashSwatch()
                Text("Average \(average)%")
            }
        }
    }
}

/// Short dashed line used in chart legends.
struct DetailDashSwatch: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 1))
            path.addLine(to: CGPoint(x: 16, y: 1))
        }
        .stroke(Theme.textSecondary, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        .frame(width: 16, height: 2)
    }
}
