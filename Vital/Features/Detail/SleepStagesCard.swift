import SwiftUI
import VitalCore

/// Hypnogram + stage legend, or a calm note when the source writes no stages.
struct SleepStagesCard: View {
    let night: NightSleep

    private struct StageEntry: Identifiable {
        var stage: SleepStage
        var title: String
        var minutes: Double
        var id: SleepStage { stage }
    }

    private var entries: [StageEntry] {
        [
            StageEntry(stage: .awake, title: String(localized: "Awake"), minutes: night.minutes(in: .awake)),
            StageEntry(stage: .rem, title: String(localized: "REM"), minutes: night.minutes(in: .rem)),
            StageEntry(stage: .core, title: String(localized: "Core"), minutes: night.minutes(in: .core)),
            StageEntry(stage: .deep, title: String(localized: "Deep"), minutes: night.minutes(in: .deep))
        ]
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                if night.hasStages {
                    Hypnogram(segments: night.segments, start: night.bedtime, end: night.wakeTime)
                        .frame(minHeight: 150)
                    DetailDivider()
                    legend
                } else {
                    unavailable
                }
            }
        }
    }

    private var legend: some View {
        LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)],
                  alignment: .leading, spacing: Theme.Space.s) {
            ForEach(entries) { entry in
                HStack(spacing: 6) {
                    Circle().fill(Theme.color(for: entry.stage)).frame(width: 8, height: 8)
                    Text(entry.title).foregroundStyle(Theme.textSecondary)
                    Text(TodayFormat.duration(entry.minutes))
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.textPrimary)
                }
                .font(.vCaption)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var unavailable: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            HStack(spacing: Theme.Space.s) {
                Image(systemName: "info.circle")
                    .fontWeight(.medium)
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
                Text("Stages unavailable from this source")
                    .font(.vTitle)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("\(night.sourceName) records time asleep and in bed only, so your Sleep score leaves out restorative sleep and weighs the rest a little more.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("Asleep \(TodayFormat.duration(night.asleepMinutes)) · awake \(TodayFormat.duration(night.awakeMinutes))")
                .font(.vCaption)
                .foregroundStyle(Theme.textPrimary)
        }
    }
}
