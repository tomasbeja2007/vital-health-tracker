import SwiftUI
import VitalCore

/// One stacked tinted card (icon chip, title, status word, big light number, range slider); opens its detail.
struct VitalsCardLink: View {
    let item: VitalsCardItem

    private var reading: VitalsReading { item.reading }

    var body: some View {
        NavigationLink(value: item.route) {
            TintedMetricCard(metric: reading.kind,
                             title: LocalizedStringKey(reading.name),
                             status: reading.status.key,
                             statusColor: reading.ink,
                             value: reading.valueText,
                             unit: reading.unitText,
                             tint: reading.tint) {
                MetricRangeSlider(range: reading.domain,
                                  usual: reading.sliderUsual,
                                  value: reading.value,
                                  tint: reading.tint,
                                  minLabel: reading.minLabel,
                                  maxLabel: reading.maxLabel)
            }
        }
        .pressable()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(reading.accessibilityText))
        .accessibilityHint(Text("Opens the details"))
        .accessibilityAddTraits(.isButton)
    }
}

/// Skeleton placeholders while the first load runs (no spinners).
struct VitalsSkeleton: View {
    var body: some View {
        VStack(spacing: 10) {
            SkeletonCard(height: 64)
                .padding(.bottom, 6)
            ForEach(0..<5, id: \.self) { _ in
                SkeletonCard(height: 116)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Loading your vitals"))
    }
}
