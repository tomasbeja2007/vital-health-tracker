import SwiftUI
import VitalCore

/// Builds the "8 above" / "3 below" / "Usual" deltas used by every BaselineRow on the detail screens.
enum DetailDelta {
    enum Style { case plain(digits: Int), unit(String), percent }

    /// - Parameter higherIsBetter: true / false, or nil when any deviation is the less favourable side.
    static func make(value: Double, baseline: Double, flatWithin: Double, style: Style,
                     higherIsBetter: Bool?) -> BaselineRow.Delta {
        let diff = value - baseline
        guard abs(diff) > flatWithin else {
            return BaselineRow.Delta(text: String(localized: "Usual"), direction: .flat, color: Theme.textSecondary)
        }
        let favourable = higherIsBetter.map { $0 == (diff > 0) } ?? false
        let color = favourable ? Theme.thriving : Theme.steady
        let amount = amountText(abs(diff), baseline: baseline, style: style)
        if diff > 0 {
            return BaselineRow.Delta(text: String(localized: "\(amount) above"), direction: .up, color: color)
        }
        return BaselineRow.Delta(text: String(localized: "\(amount) below"), direction: .down, color: color)
    }

    private static func amountText(_ magnitude: Double, baseline: Double, style: Style) -> String {
        switch style {
        case .plain(let digits):
            return VitalFormat.number(magnitude, digits: digits)
        case .unit(let unit):
            return "\(VitalFormat.number(magnitude)) \(unit)"
        case .percent:
            let percent = baseline > 0 ? magnitude / baseline * 100 : 0
            return "\(VitalFormat.number(percent))%"
        }
    }

    /// Whether a metric's higher values are the favourable side for Recovery.
    static func higherIsBetter(_ kind: MetricKind) -> Bool? {
        switch kind {
        case .hrv, .sleep, .steps, .activeEnergy, .exerciseMinutes, .recovery, .vo2Max: return true
        case .restingHeartRate: return false
        default: return nil
        }
    }
}

/// Tiny horizontal range bar: track, usual range in tint, dot for today.
struct DetailMiniRange: View {
    let value: Double
    let usual: ClosedRange<Double>
    let tint: Color

    private var domain: ClosedRange<Double> {
        let pad = max((usual.upperBound - usual.lowerBound) * 0.5, 0.0001)
        let low = min(usual.lowerBound - pad, value)
        let high = max(usual.upperBound + pad, value)
        return low...high
    }

    private func x(_ v: Double, width: CGFloat) -> CGFloat {
        let span = domain.upperBound - domain.lowerBound
        return CGFloat((v - domain.lowerBound) / span) * width
    }

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            ZStack(alignment: .leading) {
                Capsule(style: .continuous).fill(Theme.stroke).frame(height: 4)
                Capsule(style: .continuous)
                    .fill(tint.opacity(0.45))
                    .frame(width: max(4, x(usual.upperBound, width: w) - x(usual.lowerBound, width: w)), height: 4)
                    .offset(x: x(usual.lowerBound, width: w))
                Circle()
                    .fill(tint)
                    .frame(width: 8, height: 8)
                    .offset(x: min(max(x(value, width: w) - 4, 0), w - 8))
            }
            .frame(height: 8)
        }
        .frame(width: 56, height: 8)
        .accessibilityHidden(true)
    }
}

/// One Recovery contributor: icon chip, label, 30-day baseline, value, delta and a tiny range bar.
struct DetailContributorRow: View {
    let contributor: RecoveryContributor

    private var kind: MetricKind { contributor.metric }
    private var digits: Int { TodayCopy.digits(kind) }
    private var unit: String { TodayCopy.unit(kind) }

    private var baselineText: String {
        guard let b = contributor.baseline else { return String(localized: "Building your 30-day baseline") }
        let median = VitalFormat.number(b.median, digits: digits)
        return kind == .sleep ? String(localized: "30-day: \(median)%") : String(localized: "30-day: \(median) \(unit)")
    }

    private var delta: BaselineRow.Delta? {
        guard let b = contributor.baseline else { return nil }
        return DetailDelta.make(value: contributor.value, baseline: b.median, flatWithin: b.spread * 0.5,
                                style: .plain(digits: digits), higherIsBetter: DetailDelta.higherIsBetter(kind))
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            BaselineRow(icon: TodayCopy.symbol(kind), tint: TodayCopy.tint(kind),
                        label: LocalizedStringKey(TodayCopy.metric(kind)), baselineText: baselineText,
                        value: VitalFormat.number(contributor.value, digits: digits), unit: unit, delta: delta)
            if let b = contributor.baseline {
                DetailMiniRange(value: contributor.value, usual: b.usualRange, tint: TodayCopy.tint(kind))
                    .padding(.bottom, Theme.Space.m)
            }
        }
    }
}
