import SwiftUI
import VitalCore

/// Huge light number + unit + status chip, the personal range line and the range slider.
struct MetricDetailHero: View {
    let model: MetricDetailModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let reading = model.reading {
                valueRow(reading)
                rangeRow
                    .padding(.top, 14)
                MetricRangeSlider(range: reading.domain, usual: reading.sliderUsual, value: reading.value,
                                  tint: reading.tint, minLabel: reading.minLabel, maxLabel: reading.maxLabel,
                                  labelColor: Theme.textSecondary)
                    .padding(.top, Theme.Space.s)
                    .accessibilityHidden(true)
            } else {
                emptyValue
            }
        }
    }

    private func valueRow(_ reading: VitalsReading) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(reading.valueText)
                .font(.vVitalNumber)
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(reading.unitText)
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize()
            Spacer(minLength: Theme.Space.s)
            StatusChip(reading.status.key, color: reading.ink)
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(reading.accessibilityText))
    }

    private var rangeRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                rangeText
                Spacer(minLength: Theme.Space.s)
                medianText
            }
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                rangeText
                medianText
            }
        }
    }

    private var rangeText: some View {
        Text(model.rangeText)
            .font(.vCaption)
            .foregroundStyle(Theme.textSecondary)
    }

    @ViewBuilder private var medianText: some View {
        if let median = model.medianText {
            Text(median)
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private var emptyValue: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            Text("Nothing recorded for this day yet")
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(VitalsCatalog.deviceHint(model.kind))
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Theme.Space.s)
    }
}
