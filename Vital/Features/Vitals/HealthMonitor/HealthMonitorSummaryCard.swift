import SwiftUI
import VitalCore

/// "5/5 metrics within range", the explanation and the five-tile grid.
struct HealthMonitorSummaryCard: View {
    let rows: [HealthMonitorRowItem]
    let withinCount: Int
    let total: Int

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 6, alignment: .top), count: max(min(rows.count, 5), 1))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) { count; caption }
                VStack(alignment: .leading, spacing: Theme.Space.xs) { count; caption }
            }
            Text("Each vital is compared with your own 30-day range, not a population average.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Theme.Space.s)
            if !rows.isEmpty {
                LazyVGrid(columns: columns, spacing: Theme.Space.m) {
                    ForEach(rows) { row in
                        HealthMonitorTile(row: row)
                    }
                }
                .padding(.top, 20)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Theme.Radius.card)
        .accessibilityElement(children: .contain)
    }

    private var count: some View {
        Text("\(withinCount)/\(total)")
            .font(.vMetricXL)
            .foregroundStyle(Theme.textPrimary)
            .accessibilityLabel(Text("\(withinCount) of \(total)"))
    }

    private var caption: some View {
        Text("metrics within range")
            .font(.vBody)
            .foregroundStyle(Theme.textSecondary)
    }
}

/// One grid tile: tinted icon square with a check or amber mark, short label beneath.
struct HealthMonitorTile: View {
    let row: HealthMonitorRowItem

    private var kind: MetricKind { row.reading.kind }
    private var verdict: String { row.isWithin ? String(localized: "within range") : String(localized: "outside range") }

    var body: some View {
        VStack(spacing: Theme.Space.s) {
            Image(systemName: VitalsCatalog.symbol(kind))
                .font(.vTitle)
                .foregroundStyle(row.reading.ink)
                .frame(width: 54, height: 54)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(row.reading.tint.opacity(0.16)))
                .overlay(alignment: .topTrailing) {
                    mark.offset(x: 4, y: -4)
                }
            Text(VitalsCatalog.shortLabel(kind))
                .vLabelStyle()
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(VitalsCatalog.name(kind)), \(verdict)"))
    }

    private var mark: some View {
        Image(systemName: row.isWithin ? "checkmark" : "exclamationmark")
            .font(.vLabel)
            .fontWeight(.bold)
            .foregroundStyle(Theme.onAccent)
            .frame(width: 20, height: 20)
            .background(Circle().fill(row.isWithin ? Theme.thriving : Theme.steadyFill))
            .background(Circle().fill(Theme.night).padding(-3))
    }
}
