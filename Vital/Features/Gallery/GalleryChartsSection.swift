import SwiftUI
import VitalCore

struct GalleryChartsSection: View {
    var body: some View {
        GallerySection("Charts") {
            GlassCard {
                Hypnogram(segments: DesignSamples.segments, start: DesignSamples.nightStart, end: DesignSamples.nightEnd)
            }
            GlassCard {
                ZoneBars(minutes: DesignSamples.zoneMinutes, bounds: DesignSamples.zoneBounds)
            }
            HStack(spacing: 12) {
                sparkTile("HRV", value: "62", unit: "ms", values: DesignSamples.hrvWeek, tint: Theme.tint(.hrv))
                sparkTile("Resting HR", value: "52", unit: "bpm", values: DesignSamples.restingWeek,
                          tint: Theme.tint(.restingHeartRate))
            }
            GlassCard {
                VStack(spacing: 20) {
                    MetricRangeSlider(range: 12...17, usual: 13.9...15.3, value: 14.6, tint: Theme.tint(.respiratoryRate),
                                      minLabel: "13.9", maxLabel: "15.3", labelColor: Theme.textSecondary)
                    MetricRangeSlider(range: 0...100, usual: 46...68, value: 78, tint: Theme.thriving,
                                      minLabel: "46", maxLabel: "68", labelColor: Theme.textSecondary)
                }
            }
        }
    }

    private func sparkTile(_ title: LocalizedStringKey, value: String, unit: String, values: [Double], tint: Color) -> some View {
        GlassCard(radius: Theme.Radius.tile) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).vLabelStyle().foregroundStyle(Theme.textSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: value).font(.vMetricM).foregroundStyle(Theme.textPrimary)
                    Text(verbatim: unit).font(.vCaption).foregroundStyle(Theme.textSecondary)
                }
                SparkLine(values: values, tint: tint)
            }
        }
    }
}
