import SwiftUI
import VitalCore

/// The rolling-number reveal of real lifetime totals, or a calm fresh start when there is little data.
struct HistoryRevealBody: View {
    let totals: LifetimeTotals
    /// Numbers start at zero and roll up to the real totals once the step appears.
    @State private var rolled = false

    var body: some View {
        if totals.nights >= 4 {
            VStack(alignment: .leading, spacing: 40) {
                nights
                if totals.steps >= 1 { steps }
            }
            .padding(.top, 8)
            .onAppear(perform: roll)
        } else {
            freshStart
        }
    }

    private func roll() {
        guard !rolled else { return }
        rolled = true
    }

    private var nights: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("You've slept")
                .font(.vSerif(22))
                .foregroundStyle(Theme.textSecondary)
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                RollingNumber(value: rolled ? totals.nights : 0, font: .vMetric(65))
                Text("nights")
                    .font(.vSerif(22))
                    .foregroundStyle(Theme.textPrimary)
            }
            Text("with your iPhone nearby.")
                .font(.vSerif(22))
                .foregroundStyle(Theme.textPrimary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("You've slept \(totals.nights) nights with your iPhone nearby."))
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("and walked")
                .font(.vSerif(22))
                .foregroundStyle(Theme.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                stepsFigure
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var stepsFigure: some View {
        let millions = totals.steps / 1_000_000
        if millions >= 10 {
            RollingNumber(value: rolled ? Int(millions.rounded(.down)) : 0, font: .vMetric(41), gradient: false)
            Text("million steps.").font(.vSerif(22)).foregroundStyle(Theme.textPrimary)
        } else if millions >= 1 {
            Text(VitalFormat.number(millions, digits: 1))
                .font(.vMetric(41))
                .foregroundStyle(Theme.textPrimary)
            Text("million steps.").font(.vSerif(22)).foregroundStyle(Theme.textPrimary)
        } else {
            Text(VitalFormat.number(totals.steps))
                .font(.vMetric(41))
                .foregroundStyle(Theme.textPrimary)
            Text("steps.").font(.vSerif(22)).foregroundStyle(Theme.textPrimary)
        }
    }

    private var freshStart: some View {
        VStack(alignment: .leading, spacing: 16) {
            VitalityOrb(value: nil, band: nil, state: .calibrating, size: 72)
                .accessibilityHidden(true)
            Text("A fresh start.")
                .font(.vDisplay)
                .foregroundStyle(Theme.textPrimary)
            Text("Your first scores arrive after 4 nights.")
                .font(.vSerif(22))
                .foregroundStyle(Theme.textSecondary)
        }
    }
}

#Preview("Rich history") {
    HistoryRevealBody(totals: LifetimeTotals(nights: 2184, steps: 21_400_000, since: .now))
        .padding(24)
        .vDeepBackground()
        .previewServices()
}

#Preview("Fresh start") {
    HistoryRevealBody(totals: LifetimeTotals(nights: 1, steps: 4_000, since: nil))
        .padding(24)
        .vDeepBackground()
        .previewServices()
}
