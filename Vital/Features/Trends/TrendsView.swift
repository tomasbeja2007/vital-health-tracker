import SwiftUI
import VitalCore

/// Trends tab root: horizon with the Vitality orb, the serif 90-day story, areas and milestones.
struct TrendsView: View {
    @Environment(AppServices.self) private var services
    @State private var model = TrendsModel()
    @State private var reveal: TrendsRevealItem?

    private var loadKey: TrendsLoadKey {
        TrendsLoadKey(span: model.span, updated: services.repository.lastUpdated)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TrendsTopBar(span: $model.span)
                if let report = model.report {
                    content(report)
                } else {
                    skeleton
                }
                Color.clear.frame(height: 120)
            }
        }
        .scrollIndicators(.hidden)
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .task(id: loadKey) { await model.load(services: services) }
        .animation(.smooth, value: model.isLoaded)
        .fullScreenCover(item: $reveal) { item in
            MilestoneRevealView(kind: item.kind, unlockedOn: item.unlockedOn)
        }
    }

    private func content(_ report: TrendsReport) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.xl) {
            TrendsHorizon(vitality: report.vitality, band: model.vitalityBand, bubbles: model.bubbles)
            story(report.story)
                .padding(.horizontal, Theme.margin)
            if !report.areas.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Space.m) {
                    SectionHeader("Areas")
                    ForEach(report.areas) { area in
                        TrendsAreaCard(area: area)
                    }
                }
                .padding(.horizontal, Theme.margin)
            }
            if !model.milestones.isEmpty {
                TrendsMilestonesSection(states: model.milestones, reveal: $reveal)
            }
        }
    }

    private func story(_ insight: Insight) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            Text(insight.headline)
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(insight.body)
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var skeleton: some View {
        VStack(spacing: Theme.Space.m) {
            SkeletonCard(height: 300)
            SkeletonCard(height: 80)
            SkeletonCard(height: 170)
            SkeletonCard(height: 170)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, Theme.Space.l)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Loading your trends"))
    }
}

/// Avatar · "Trends" · 90D / 1Y pills.
struct TrendsTopBar: View {
    @Binding var span: TrendsSpan
    @Environment(AppServices.self) private var services

    private var options: [(TrendsSpan, LocalizedStringKey)] {
        TrendsSpan.allCases.map { ($0, $0.label) }
    }

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            AvatarButton(initials: VitalsText.initials(services.settings.profile.name)) {
                services.showSettings = true
            }
            .accessibilityLabel(Text("Profile and settings"))
            Spacer(minLength: 0)
            Text("Trends")
                .font(.vTitle)
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            SegmentedPills(options: options, selection: $span)
                .frame(width: 112)
                .sensoryFeedback(.selection, trigger: span)
        }
        .padding(.horizontal, Theme.margin)
        .padding(.top, Theme.Space.xs)
        .frame(minHeight: 52)
    }
}

#Preview("Dark") {
    NavigationStack { TrendsView() }
        .previewServices()
}

#Preview("Light") {
    NavigationStack { TrendsView() }
        .previewServices(band: .steady, timeOfDay: .day, scheme: .light)
}
