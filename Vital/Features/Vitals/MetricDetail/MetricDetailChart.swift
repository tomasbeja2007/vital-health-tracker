import SwiftUI
import Charts
import VitalCore

/// Line + area gradient in the metric's tint, a faint usual band and a scrubbable tooltip.
struct MetricDetailChart: View {
    let points: [MetricDetailPoint]
    let band: ClosedRange<Double>?
    let tint: Color
    let span: MetricDetailSpan
    let format: (Double) -> String

    @State private var rawSelection: Date? = nil

    private var firstDay: Date { points.first?.day ?? .now }
    private var lastDay: Date { points.last?.day ?? .now }

    private var yDomain: ClosedRange<Double> {
        var values = points.map(\.value)
        if let band { values += [band.lowerBound, band.upperBound] }
        let low = values.min() ?? 0
        let high = values.max() ?? 1
        let pad = max((high - low) * 0.12, 0.5)
        return (low - pad)...(high + pad)
    }

    private var selected: MetricDetailPoint? {
        guard let rawSelection else { return nil }
        return points.min { abs($0.day.timeIntervalSince(rawSelection)) < abs($1.day.timeIntervalSince(rawSelection)) }
    }

    private var axisDates: [Date] {
        guard points.count > 2 else { return points.map(\.day) }
        return [firstDay, points[points.count / 2].day, lastDay]
    }

    private var axisFormat: Date.FormatStyle {
        if span == .year { return Date.FormatStyle.dateTime.month(.abbreviated) }
        return Date.FormatStyle.dateTime.month(.abbreviated).day()
    }

    private var focus: MetricDetailPoint? { selected ?? points.last }

    var body: some View {
        let domain = yDomain
        Chart {
            if let band {
                RectangleMark(xStart: .value("Start", firstDay), xEnd: .value("End", lastDay),
                              yStart: .value("Usual low", band.lowerBound), yEnd: .value("Usual high", band.upperBound))
                    .foregroundStyle(tint.opacity(0.10))
            }
            ForEach(points) { point in
                AreaMark(x: .value("Day", point.day),
                         yStart: .value("Floor", domain.lowerBound),
                         yEnd: .value("Value", point.value))
                    .foregroundStyle(LinearGradient(colors: [tint.opacity(0.28), tint.opacity(0)],
                                                    startPoint: .top, endPoint: .bottom))
                    .interpolationMethod(.monotone)
                LineMark(x: .value("Day", point.day), y: .value("Value", point.value))
                    .foregroundStyle(tint)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
            }
            if let focus {
                PointMark(x: .value("Day", focus.day), y: .value("Value", focus.value))
                    .foregroundStyle(tint)
                    .symbolSize(56)
            }
            if let selected {
                RuleMark(x: .value("Selected", selected.day))
                    .foregroundStyle(Theme.textSecondary.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .annotation(position: .top, spacing: 4,
                                overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                        ChartTooltipPill(tooltip(selected))
                    }
            }
        }
        .chartYScale(domain: domain)
        .chartXScale(domain: firstDay...lastDay)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: axisDates) { value in
                AxisValueLabel(format: axisFormat, anchor: anchor(index: value.index, count: value.count))
                    .font(.vCaption)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .chartXSelection(value: $rawSelection)
        .sensoryFeedback(.selection, trigger: selected?.day)
        .frame(height: 160)
        .accessibilityLabel(Text("Chart of the last \(span.rawValue) days"))
        .accessibilityValue(Text(focus.map { tooltip($0) } ?? ""))
    }

    private func tooltip(_ point: MetricDetailPoint) -> String {
        "\(VitalsText.shortDay(point.day)) · \(format(point.value))"
    }

    private func anchor(index: Int, count: Int) -> UnitPoint {
        if index == 0 { return .topLeading }
        if index == count - 1 { return .topTrailing }
        return .top
    }
}
