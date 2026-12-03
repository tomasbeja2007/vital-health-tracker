import SwiftUI
import VitalCore

/// Sleep detail: ring + headline values, hypnogram, metric list, tonight's suggestion, 14 nights.
struct SleepDetailView: View {
    let day: Date
    @Environment(AppServices.self) private var services
    @State private var model = DetailModel()

    private var subtitle: String {
        let night = DayMath.adding(days: -1, to: day, calendar: .current)
        return String(localized: "Night of \(TodayFormat.shortDay(night))")
    }

    var body: some View {
        DetailScreen(title: "Sleep", subtitle: subtitle) {
            if let report = model.report {
                loaded(report)
            } else {
                SkeletonCard(height: 150)
                SkeletonCard(height: 220)
            }
        }
        .task(id: day) { await model.load(services, day: day, kind: .sleep) }
    }

    @ViewBuilder private func loaded(_ report: DailyReport) -> some View {
        if let night = report.night {
            SleepSummaryHeader(night: night, result: report.sleep)
            DetailSection("Stages", trailing: "\(TodayFormat.time(night.bedtime)) – \(TodayFormat.time(night.wakeTime))") {
                SleepStagesCard(night: night)
            }
            SleepMetricsCard(night: night, result: report.sleep, history: model.nights,
                             respiratory: report.summary?.respiratoryRate,
                             respiratoryBaseline: model.baselines[.respiratoryRate])
        } else {
            DetailNote(symbol: "moon.zzz",
                       text: "No sleep was recorded for this night. When your watch or sleep app writes to Apple Health, it shows up here.")
        }
        if let bedtime = report.bedtime {
            DetailSection("Tonight") {
                SleepTonightCard(suggestion: bedtime, day: day)
            }
        }
        if model.nights.count > 1 {
            DetailSection("Last 14 nights") {
                SleepHistoryChart(nights: Array(model.nights.suffix(14)), needMinutes: report.sleep?.needMinutes)
            }
        }
        if let insight = model.insight {
            DetailInsightBlock(insight: insight)
        }
    }
}

/// Ring on the left; asleep (big) and four facts on the right. Stacks at accessibility sizes.
struct SleepSummaryHeader: View {
    let night: NightSleep
    let result: SleepResult?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Space.l))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Theme.Space.l))
        layout {
            ring
            VStack(alignment: .leading, spacing: 6) {
                Text("Asleep").vLabelStyle().foregroundStyle(Theme.textSecondary)
                Text(TodayFormat.duration(night.asleepMinutes))
                    .font(.vMetricL)
                    .foregroundStyle(Theme.textPrimary)
                Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: Theme.Space.m) {
                    GridRow {
                        fact("In bed", TodayFormat.duration(night.inBedMinutes))
                        fact("Efficiency", "\(Int((night.efficiency * 100).rounded()))%")
                    }
                    GridRow {
                        fact("Sleep need", result.map { TodayFormat.duration($0.needMinutes) } ?? "–")
                        fact("Bedtime", TodayFormat.time(night.bedtime))
                    }
                }
                .padding(.top, Theme.Space.s)
            }
        }
        .padding(.top, Theme.Space.s)
    }

    @ViewBuilder private var ring: some View {
        if let result {
            ScoreRing(value: Double(result.score), color: Theme.sleep, size: 120, lineWidth: 11) {
                ScoreValueText(value: result.score).foregroundStyle(Theme.textPrimary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(TodayCopy.scoreAccessibility(String(localized: "Sleep"), value: result.score))
        } else {
            ScoreRing(value: 0, color: Theme.sleep, size: 120, lineWidth: 11, state: .calibrating) {
                Text("Calibrating").font(.vLabel).foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private func fact(_ title: LocalizedStringKey, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).vLabelStyle().foregroundStyle(Theme.textSecondary)
            Text(value).font(.vMetric(17)).foregroundStyle(Theme.textPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Dark") {
    NavigationStack { SleepDetailView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .thriving, scheme: .dark)
}

#Preview("Light") {
    NavigationStack { SleepDetailView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .steady, scheme: .light)
}
