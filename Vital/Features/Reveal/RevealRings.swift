import SwiftUI
import VitalCore

/// The three reveal rings; values animate from 0 when `drawn` flips.
struct RevealRingsRow: View {
    let report: DailyReport
    let drawn: [Bool]

    private var range: ClosedRange<Double>? {
        report.suggestedEffort.map { Double($0.lowerBound)...Double($0.upperBound) }
    }

    var body: some View {
        HStack(spacing: Theme.Space.l) {
            RevealRing(title: "Sleep", value: report.sleep?.score, color: Theme.sleep, range: nil, drawn: drawn[0])
            RevealRing(title: "Recovery", value: report.recovery?.score,
                       color: report.recovery.map { Theme.color(for: $0.band) } ?? Theme.thriving,
                       range: nil, drawn: drawn[1])
            RevealRing(title: "Effort", value: report.effort.score, color: Theme.effort, range: range, drawn: drawn[2])
        }
        .padding(.horizontal, Theme.margin)
    }
}

struct RevealRing: View {
    let title: LocalizedStringKey
    let value: Int?
    let color: Color
    let range: ClosedRange<Double>?
    let drawn: Bool

    private var shown: Int { drawn ? (value ?? 0) : 0 }

    var body: some View {
        VStack(spacing: 10) {
            ScoreRing(value: Double(shown), color: color, size: 92, range: drawn ? range : nil, showsDisc: true) {
                ScoreValueText(value: shown)
            }
            ScoreRingLabel(title)
        }
        .foregroundStyle(Theme.textPrimary)
        .frame(maxWidth: .infinity)
    }
}
