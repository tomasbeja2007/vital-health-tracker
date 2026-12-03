import SwiftUI
import VitalCore

/// Vitals card: radius 28, metric tint wash (22 % → 8 % Dark, 16 % → 5 % Light) over surface.
/// Left: icon chip, title, status word, big light number + unit. Right: `trailing` (usually a range slider).
struct TintedMetricCard<Trailing: View>: View {
    let metric: MetricKind
    let title: LocalizedStringKey
    let status: LocalizedStringKey
    let statusColor: Color
    let value: String
    let unit: String
    /// Wash colour override (e.g. the Recovery card follows today's band); nil = `Theme.tint(metric)`.
    let washTint: Color?
    private let trailing: Trailing

    @Environment(\.colorScheme) private var scheme

    init(metric: MetricKind, title: LocalizedStringKey, status: LocalizedStringKey, statusColor: Color,
         value: String, unit: String, tint: Color? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.metric = metric
        self.title = title
        self.status = status
        self.statusColor = statusColor
        self.value = value
        self.unit = unit
        self.washTint = tint
        self.trailing = trailing()
    }

    /// Warm hues go muddy at 22 % over slate, so they wash at 16 % in Dark.
    private var washOpacities: (Double, Double) {
        if scheme == .light { return (0.16, 0.05) }
        switch metric {
        case .wristTemperature, .steps, .activeEnergy, .exerciseMinutes, .weight: return (0.16, 0.08)
        default: return (0.22, 0.08)
        }
    }

    var body: some View {
        let tint = washTint ?? Theme.tint(metric)
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.vital, style: .continuous)
        VStack(alignment: .leading, spacing: 8) {
            header(tint: tint)
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: value)
                        .font(.vVitalNumber)
                        .tracking(-1.5)
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(verbatim: unit)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.washText2)
                        .fixedSize()
                }
                .padding(.bottom, -4)
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing.frame(width: 132)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
        .background(washBackground(tint: tint, shape: shape))
        .clipShape(shape)
        .accessibilityElement(children: .combine)
    }

    private func header(tint: Color) -> some View {
        HStack(spacing: 10) {
            IconChip(systemName: Theme.symbol(for: metric), tint: Theme.ink(metric), size: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(status)
                    .font(.caption2.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(statusColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func washBackground(tint: Color, shape: RoundedRectangle) -> some View {
        let (hi, lo) = washOpacities
        let palette = GlassPalette(scheme: scheme)
        return ZStack {
            shape.fill(Theme.surface)
            shape.fill(LinearGradient(colors: [tint.opacity(hi), tint.opacity(lo)],
                                      startPoint: .topLeading, endPoint: .bottomTrailing))
            shape.strokeBorder(LinearGradient(stops: [.init(color: palette.edge, location: 0),
                                                      .init(color: palette.edge.opacity(0), location: 0.3)],
                                              startPoint: .top, endPoint: .bottom), lineWidth: 1)
        }
        .shadow(color: palette.shadow, radius: 10, x: 0, y: 6)
    }
}

#Preview("Dark") {
    VStack(spacing: 10) {
        TintedMetricCard(metric: .hrv, title: "Heart rate variability", status: "Optimal", statusColor: Theme.ink(.hrv),
                         value: "62", unit: "ms") {
            MetricRangeSlider(range: 30...80, usual: 44...66, value: 62, tint: Theme.tint(.hrv), minLabel: "44", maxLabel: "66")
        }
        TintedMetricCard(metric: .steps, title: "Steps", status: "Above range", statusColor: Theme.ink(.steps),
                         value: "12,486", unit: "steps") {
            MetricRangeSlider(range: 2000...16000, usual: 6500...10500, value: 12486, tint: Theme.tint(.steps),
                              minLabel: "6.5k", maxLabel: "10.5k")
        }
    }
    .designPreview(.dark)
}

#Preview("Light") {
    TintedMetricCard(metric: .restingHeartRate, title: "Resting heart rate", status: "In range",
                     statusColor: Theme.ink(.restingHeartRate), value: "52", unit: "bpm") {
        MetricRangeSlider(range: 44...66, usual: 50...58, value: 52, tint: Theme.tint(.restingHeartRate), minLabel: "50", maxLabel: "58")
    }
    .designPreview(.light)
}
