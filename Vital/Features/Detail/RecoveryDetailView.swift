import SwiftUI
import VitalCore

/// Recovery detail: big ring + band word, contributors vs baseline, 30-day bars, insight.
struct RecoveryDetailView: View {
    let day: Date
    @Environment(AppServices.self) private var services
    @State private var model = DetailModel()

    var body: some View {
        DetailScreen(title: "Recovery", subtitle: TodayFormat.shortDay(day)) {
            if let report = model.report {
                content(report)
            } else {
                SkeletonCard(height: 220)
                SkeletonCard(height: 280)
            }
        }
        .task(id: day) { await model.load(services, day: day, kind: .recovery) }
    }

    @ViewBuilder private func content(_ report: DailyReport) -> some View {
        if let recovery = report.recovery {
            RecoveryHero(recovery: recovery, average: model.recoveryAverage)
            DetailSection("What shaped it", trailing: "vs your 30 days") {
                RecoveryContributorsCard(contributors: recovery.contributors, day: day)
            }
        } else {
            DetailNote(symbol: "heart.text.square",
                       text: "Recovery needs last night's HRV or resting heart rate. Wear your watch to bed and it appears here in the morning.")
        }
        if !model.history.isEmpty {
            DetailSection("Last 30 days") {
                RecoveryHistoryChart(history: model.history, day: day, average: model.recoveryAverage)
            }
        }
        if let insight = model.insight {
            DetailInsightBlock(insight: insight)
        }
    }
}

struct RecoveryHero: View {
    let recovery: RecoveryResult
    let average: Int?

    private var color: Color { Theme.color(for: recovery.band) }

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            ScoreRing(value: Double(recovery.score), color: color, size: 188, lineWidth: 14) {
                VStack(spacing: Theme.Space.s) {
                    ScoreValueText(value: recovery.score, font: .vMetricXL)
                        .foregroundStyle(Theme.textPrimary)
                    Text(TodayCopy.band(recovery.band))
                        .vLabelStyle()
                        .foregroundStyle(color)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(TodayCopy.scoreAccessibility(String(localized: "Recovery"), value: recovery.score,
                                                             band: recovery.band))
            if let average {
                Text("Your 30-day average is \(average)%")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Space.m)
    }
}

struct RecoveryContributorsCard: View {
    let contributors: [RecoveryContributor]
    let day: Date

    private static let order: [MetricKind] = [.hrv, .restingHeartRate, .sleep, .respiratoryRate]

    private var sorted: [RecoveryContributor] {
        contributors.sorted { lhs, rhs in
            (Self.order.firstIndex(of: lhs.metric) ?? 99) < (Self.order.firstIndex(of: rhs.metric) ?? 99)
        }
    }

    var body: some View {
        GlassCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(sorted.enumerated()), id: \.element.metric) { index, contributor in
                    if index > 0 { DetailDivider() }
                    NavigationLink(value: route(contributor.metric)) {
                        DetailContributorRow(contributor: contributor)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Space.l)
        }
    }

    private func route(_ metric: MetricKind) -> Route {
        metric == .sleep ? .sleep(day) : .metric(metric, day)
    }
}

#Preview("Thriving · Dark") {
    NavigationStack { RecoveryDetailView(day: AppServices.preview().selectedDay) }
        .previewServices(band: .thriving, scheme: .dark)
}

#Preview("Low · Light") {
    NavigationStack { RecoveryDetailView(day: AppServices.preview(band: .low).selectedDay) }
        .previewServices(band: .low, timeOfDay: .night, scheme: .light)
}

#Preview("Steady · Dark") {
    NavigationStack { RecoveryDetailView(day: AppServices.preview(band: .steady).selectedDay) }
        .previewServices(band: .steady, scheme: .dark)
}
