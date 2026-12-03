import SwiftUI
import VitalCore

struct GalleryCardsSection: View {
    var body: some View {
        GallerySection("Cards") {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Plenty in the tank today.").font(.vHeadline).foregroundStyle(Theme.textPrimary)
                    Text("Your HRV is 8 ms above your 30-day median and your resting heart rate is 3 bpm lower.")
                        .font(.vBody)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    PillButton("Why 78%?", systemImage: "chevron.right") {}
                }
            }
            TintedMetricCard(metric: .hrv, title: "Heart rate variability", status: "Optimal",
                             statusColor: Theme.ink(.hrv), value: "62", unit: "ms") {
                MetricRangeSlider(range: 30...80, usual: 44...66, value: 62, tint: Theme.tint(.hrv),
                                  minLabel: "44", maxLabel: "66")
            }
            TintedMetricCard(metric: .restingHeartRate, title: "Resting heart rate", status: "Outside range",
                             statusColor: Theme.ink(.restingHeartRate), value: "61", unit: "bpm") {
                MetricRangeSlider(range: 44...66, usual: 50...58, value: 61, tint: Theme.tint(.restingHeartRate),
                                  minLabel: "50", maxLabel: "58")
            }
            VStack(spacing: 0) {
                BaselineRow(icon: Theme.symbol(for: .hrv), tint: Theme.ink(.hrv), label: "HRV", baselineText: "30-day: 54 ms",
                            value: "62", unit: "ms", delta: .init(text: "8 above", direction: .up, color: Theme.thriving))
                Hairline()
                BaselineRow(icon: Theme.symbol(for: .restingHeartRate), tint: Theme.ink(.restingHeartRate),
                            label: "Resting heart rate", baselineText: "30-day: 55 bpm", value: "52", unit: "bpm",
                            delta: .init(text: "3 below", direction: .down, color: Theme.thriving))
                Hairline()
                BaselineRow(icon: Theme.symbol(for: .respiratoryRate), tint: Theme.ink(.respiratoryRate),
                            label: "Respiratory rate", baselineText: "30-day: 14.5", value: "14.6", unit: "br/min", delta: nil)
            }
            .padding(.horizontal, 16)
            .glassCard()
            HStack(spacing: 8) {
                StatusChip("Thriving", color: Theme.thriving)
                StatusChip("Steady", color: Theme.steady)
                StatusChip("Low", color: Theme.low)
            }
            HStack(spacing: 8) {
                ForEach(StressLevel.allCases, id: \.self) { level in
                    IconChip(systemName: "gauge.with.dots.needle.33percent", tint: Theme.color(for: level))
                }
            }
            SkeletonCard(height: 116)
            EmptyStateView(title: "No sleep found for last night.",
                           message: "If you wore your watch to bed, it can take a few minutes to sync.",
                           primaryTitle: "Check again", primary: {},
                           secondaryTitle: "Explore with sample data", secondary: {})
        }
    }
}
