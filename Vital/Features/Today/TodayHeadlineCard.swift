import SwiftUI
import VitalCore

/// Serif daily headline, one supporting sentence and the "Why 78%?" pill.
struct TodayHeadlineCard: View {
    let insight: Insight
    var eyebrow: LocalizedStringKey?
    let recoveryScore: Int?
    let onWhy: () -> Void

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                if let eyebrow {
                    Text(eyebrow)
                        .vLabelStyle()
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.bottom, 2)
                }
                Text(insight.headline)
                    .font(.vHeadline)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !insight.body.isEmpty {
                    Text(insight.body)
                        .font(.vBody)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let recoveryScore {
                    PillButton("Why \(recoveryScore)%?", systemImage: "chevron.right", action: onWhy)
                        .padding(.top, Theme.Space.s)
                        .accessibilityHint(Text("Shows what shaped today's Recovery"))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Calibrating headline: label, serif line naming when scores arrive, and night dots.
struct TodayCalibratingCard: View {
    let remaining: Int
    let insight: Insight

    private var done: Int { max(0, Calibration.minimumPoints - remaining) }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.s) {
                Text("Calibrating · \(remaining) more nights")
                    .vLabelStyle()
                    .foregroundStyle(Theme.textSecondary)
                Text(insight.headline)
                    .font(.vHeadline)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                Text("\(Brand.name) is learning your usual sleep and heart rhythm from \(done) nights so far. Scores begin after 4 nights and settle in by night 14.")
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    ForEach(0..<Calibration.minimumPoints, id: \.self) { index in
                        Capsule(style: .continuous)
                            .fill(index < done ? Theme.calm : Theme.stroke)
                            .frame(width: 28, height: 6)
                    }
                }
                .padding(.top, Theme.Space.xs)
                .accessibilityElement()
                .accessibilityLabel(Text("\(done) of 4 nights recorded"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
