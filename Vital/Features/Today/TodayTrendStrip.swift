import SwiftUI
import VitalCore

/// 7-day HRV and resting HR sparklines with the 30-day baseline in the corner.
struct TodayTrendStrip: View {
    let hrv: [MetricPoint]
    let rhr: [MetricPoint]
    let hrvBaseline: Baseline?
    let rhrBaseline: Baseline?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Space.m))
            : AnyLayout(HStackLayout(spacing: Theme.Space.m))
        layout {
            TodayTrendTile(kind: .hrv, points: hrv, baseline: hrvBaseline)
            TodayTrendTile(kind: .restingHeartRate, points: rhr, baseline: rhrBaseline)
        }
    }
}

struct TodayTrendTile: View {
    let kind: MetricKind
    let points: [MetricPoint]
    let baseline: Baseline?

    private var title: String { kind == .hrv ? String(localized: "HRV") : String(localized: "Resting HR") }
    private var latest: Double? { points.last?.value }
    private var baselineText: String? {
        baseline.map { String(localized: "30-day \(VitalFormat.number($0.median))") }
    }

    var body: some View {
        NavigationLink(value: Route.metric(kind, points.last?.day ?? DayMath.startOfDay(.now, calendar: .current))) {
            GlassCard(radius: Theme.Radius.tile) {
                VStack(alignment: .leading, spacing: 6) {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline) { header }
                        VStack(alignment: .leading, spacing: 2) { header }
                    }
                    value
                    SparkLine(values: points.map(\.value), tint: Theme.tint(kind), highlightLast: true)
                        .frame(height: 34)
                        .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
        .pressable()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibility)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var header: some View {
        Text(title).vLabelStyle().foregroundStyle(Theme.textSecondary)
        Spacer(minLength: 4)
        if let baselineText {
            Text(baselineText).font(.vCaption).foregroundStyle(Theme.textTertiary)
        }
    }

    @ViewBuilder private var value: some View {
        if let latest {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(VitalFormat.number(latest)).font(.vMetricM).foregroundStyle(Theme.textPrimary)
                Text(TodayCopy.unit(kind)).font(.vCaption).foregroundStyle(Theme.textSecondary)
            }
        } else {
            Text("Not recorded this week")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var accessibility: String {
        guard let latest else { return String(localized: "\(title), not recorded this week") }
        let base = baseline.map { VitalFormat.number($0.median) } ?? "–"
        return String(localized: "\(title), \(VitalFormat.number(latest)) \(TodayCopy.unit(kind)), 30-day median \(base)")
    }
}
