import SwiftUI
import VitalCore

/// Effort detail: ring with suggested range, HR zones, workouts, activity vs baseline, Effort vs Recovery.
struct EffortDetailView: View {
    let day: Date
    @Environment(AppServices.self) private var services
    @State private var model = DetailModel()

    var body: some View {
        DetailScreen(title: "Effort", subtitle: TodayFormat.shortDay(day)) {
            if let report = model.report {
                loaded(report)
            } else {
                SkeletonCard(height: 220)
                SkeletonCard(height: 200)
            }
        }
        .task(id: day) { await model.load(services, day: day, kind: .effort) }
    }

    @ViewBuilder private func loaded(_ report: DailyReport) -> some View {
        EffortHero(effort: report.effort, suggested: report.suggestedEffort, band: report.recovery?.band)
        if !report.effort.zoneMinutes.isEmpty && !report.effort.estimatedFromMovement {
            DetailSection("Heart rate zones", trailing: "\(totalZoneMinutes(report)) min") {
                EffortZonesCard(effort: report.effort, zones: zones(for: report))
            }
        }
        if !report.workouts.isEmpty {
            DetailSection("Workouts") {
                EffortWorkoutsCard(workouts: report.workouts)
            }
        }
        if let summary = report.summary {
            EffortActivityCard(summary: summary, baselines: model.baselines)
        }
        if model.history.count > 1 {
            DetailSection("Effort and recovery · 14 days") {
                EffortRecoveryChart(history: model.history)
            }
        }
        if let insight = model.insight {
            DetailInsightBlock(insight: insight)
        }
    }

    private func totalZoneMinutes(_ report: DailyReport) -> Int {
        Int(report.effort.zoneMinutes.values.reduce(0, +).rounded())
    }

    /// Heart-rate reserve zones, built the way `DailyEngine` builds them: today's resting HR (or its baseline)
    /// and the max estimated from the previous 90 days' daily maxima plus today's.
    private func zones(for report: DailyReport) -> HeartRateZones {
        let resting = report.summary?.restingHeartRate ?? model.baselines[.restingHeartRate]?.median ?? 60
        let maxima = model.dailyMaxima + [report.summary?.maxHeartRate].compactMap { $0 }
        let age = services.settings.profile.age(on: day, calendar: .current)
        return HeartRateZones(resting: resting, max: MaxHeartRate.estimate(observedDailyMaxima: maxima, age: age))
    }
}

struct EffortHero: View {
    let effort: EffortResult
    let suggested: ClosedRange<Int>?
    let band: Band?

    private var rangeWord: String? {
        guard let suggested else { return nil }
        if effort.score < suggested.lowerBound { return String(localized: "Below") }
        if effort.score > suggested.upperBound { return String(localized: "Above") }
        return String(localized: "In range")
    }

    private var caption: String? {
        guard let s = suggested, let band else { return nil }
        let lo = s.lowerBound, hi = s.upperBound
        switch band {
        case .thriving: return String(localized: "Suggested \(lo)–\(hi)% today, because Recovery is Thriving")
        case .steady: return String(localized: "Suggested \(lo)–\(hi)% today, because Recovery is Steady")
        case .low: return String(localized: "Suggested \(lo)–\(hi)% today, because Recovery is Low")
        }
    }

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            ScoreRing(value: Double(effort.score), color: Theme.effort, size: 188, lineWidth: 14,
                      range: suggested.map { Double($0.lowerBound)...Double($0.upperBound) }) {
                VStack(spacing: Theme.Space.s) {
                    ScoreValueText(value: effort.score, font: .vMetricXL).foregroundStyle(Theme.textPrimary)
                    if let rangeWord {
                        Text(rangeWord).vLabelStyle().foregroundStyle(Theme.effort)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Effort, \(effort.score) percent, \(rangeWord ?? "")"))
            VStack(spacing: Theme.Space.xs) {
                if let caption {
                    Text(caption)
                }
                if effort.estimatedFromMovement {
                    Text("Estimated from movement")
                }
            }
            .font(.vCaption)
            .foregroundStyle(Theme.textSecondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Space.m)
    }
}

#Preview("Thriving · Dark") {
    NavigationStack { EffortDetailView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .thriving, scheme: .dark)
}

#Preview("Low · Light") {
    NavigationStack { EffortDetailView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .low, timeOfDay: .night, scheme: .light)
}
