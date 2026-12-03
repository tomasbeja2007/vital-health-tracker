import SwiftUI
import Charts
import VitalCore

/// Asleep duration for the last 14 nights, lavender bars, dashed line at sleep need.
struct SleepHistoryChart: View {
    nonisolated struct Bar: Identifiable, Sendable {
        var day: Date
        var hours: Double
        var minutes: Double
        var id: Date { day }
    }

    let bars: [Bar]
    let needHours: Double?
    let needMinutes: Double?
    @State private var selected: Date?

    init(nights: [NightSleep], needMinutes: Double?) {
        self.bars = nights.map { Bar(day: $0.wakeDay, hours: $0.asleepMinutes / 60, minutes: $0.asleepMinutes) }
        self.needMinutes = needMinutes
        self.needHours = needMinutes.map { $0 / 60 }
    }

    private var calendar: Calendar { .current }
    private var focus: Bar? {
        guard let selected else { return bars.last }
        return bars.first { calendar.isDate($0.day, inSameDayAs: selected) }
    }
    private var maxHours: Double { max(bars.map(\.hours).max() ?? 8, needHours ?? 8, 8) + 1 }
    private var axisDates: [Date] {
        guard let first = bars.first?.day, let last = bars.last?.day else { return [] }
        return [first, bars[bars.count / 2].day, last]
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                if let needMinutes {
                    HStack(spacing: 6) {
                        DetailDashSwatch()
                        Text("Need \(TodayFormat.duration(needMinutes))")
                    }
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                }
                chart.frame(height: 160)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Time asleep, last 14 nights"))
    }

    private var chart: some View {
        let focusID = focus?.id
        return Chart {
            ForEach(bars) { bar in
                if bar.id == focusID {
                    // One mark per night: a second BarMark at the same x would stack on top of the first.
                    BarMark(x: .value("Night", bar.day, unit: .day), y: .value("Hours asleep", bar.hours))
                        .foregroundStyle(Theme.sleep)
                        .cornerRadius(3)
                        .annotation(position: .top, spacing: 6,
                                    overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                            ChartTooltipPill(tooltip(bar))
                        }
                } else {
                    BarMark(x: .value("Night", bar.day, unit: .day), y: .value("Hours asleep", bar.hours))
                        .foregroundStyle(Theme.sleep)
                        .opacity(0.45)
                        .cornerRadius(3)
                }
            }
            if let needHours {
                RuleMark(y: .value("Need", needHours))
                    .foregroundStyle(Theme.textSecondary)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            }
        }
        .chartYScale(domain: 0...maxHours)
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
        let weekday = bar.day.formatted(.dateTime.weekday(.abbreviated))
        return String(localized: "\(weekday) · \(TodayFormat.duration(bar.minutes))")
    }
}
