import SwiftUI
import VitalCore

/// Icon chip · name + range · 14-night sparkline · value + status word.
struct HealthMonitorRow: View {
    let row: HealthMonitorRowItem
    @Environment(\.dynamicTypeSize) private var typeSize

    private var reading: VitalsReading { row.reading }
    private var statusColour: Color { row.isWithin ? Theme.thriving : Theme.steady }
    private var statusText: LocalizedStringKey { row.isWithin ? "In range" : "Outside range" }

    private var rangeLine: String {
        guard let range = reading.rangeText else { return String(localized: "Range still building") }
        if reading.kind == .wristTemperature { return String(localized: "Usual \(range)") }
        return String(localized: "Range \(range)")
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Space.s) {
                    HStack(spacing: Theme.Space.m) { chip; meta }
                    HStack { spark; Spacer(minLength: Theme.Space.s); valueColumn }
                }
            } else {
                HStack(spacing: Theme.Space.s) {
                    chip
                    meta.frame(maxWidth: .infinity, alignment: .leading)
                    spark
                    valueColumn.frame(minWidth: 80, alignment: .trailing)
                }
            }
        }
        .padding(.vertical, 13)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(reading.accessibilityText))
        .accessibilityValue(Text(statusText))
    }

    private var chip: some View {
        IconChip(systemName: VitalsCatalog.symbol(reading.kind), tint: reading.tint, size: 36)
    }

    private var meta: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(reading.name)
                .font(.vBody.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(rangeLine)
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var spark: some View {
        SparkLine(values: row.spark, tint: reading.tint)
            .frame(width: 48, height: 30)
            .accessibilityHidden(true)
    }

    private var valueColumn: some View {
        VStack(alignment: .trailing, spacing: Theme.Space.xs) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(reading.valueText)
                    .font(.vMetric(19))
                    .foregroundStyle(Theme.textPrimary)
                Text(reading.unitText)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .fixedSize()
            HStack(spacing: Theme.Space.xs) {
                Image(systemName: row.isWithin ? "checkmark" : "exclamationmark.triangle")
                    .font(.vLabel)
                Text(statusText)
                    .vLabelStyle()
                    .fixedSize()
            }
            .foregroundStyle(statusColour)
        }
    }
}
