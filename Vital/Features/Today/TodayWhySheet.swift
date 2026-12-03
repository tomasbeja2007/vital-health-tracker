import SwiftUI
import VitalCore

/// "Why 78%?" — which inputs shaped Recovery, with their deltas from the 30-day baseline.
struct TodayWhySheet: View {
    let recovery: RecoveryResult
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.l) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Why \(recovery.score)%?")
                        .font(.vHeadline)
                        .foregroundStyle(Theme.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    StatusChip(LocalizedStringKey(TodayCopy.band(recovery.band)), color: Theme.color(for: recovery.band))
                }
                Text("Recovery compares this morning with your own last 30 days. These inputs shaped it, strongest first.")
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                GlassCard(padding: 0) {
                    VStack(spacing: 0) {
                        ForEach(Array(sorted.enumerated()), id: \.element.metric) { index, contributor in
                            if index > 0 { Rectangle().fill(Theme.stroke).frame(height: 1) }
                            DetailContributorRow(contributor: contributor)
                        }
                    }
                    .padding(.horizontal, Theme.Space.l)
                }
                PillButton("Done") { dismiss() }
                    .frame(maxWidth: .infinity)
            }
            .padding(Theme.margin)
            .padding(.top, Theme.Space.s)
        }
        .scrollIndicators(.hidden)
        .background(Theme.night.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var sorted: [RecoveryContributor] {
        recovery.contributors.sorted { abs($0.z) > abs($1.z) }
    }
}
