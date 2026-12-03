import SwiftUI

/// Visual state of a `ScoreRing`. Top-level so it can be named without the ring's generic parameter;
/// `ScoreRing.State` is a typealias for it.
enum ScoreRingState: Sendable, Hashable {
    /// A score: round-capped arc with a faint glow, drawn in with a spring.
    case value
    /// Not enough nights yet: a thin sweeping arc, no score arc.
    case calibrating
    /// No data: track only.
    case ghost
    /// A past or partial score: arc at reduced opacity, no glow.
    case dimmed
}

/// Thick instrument ring: track at stroke 8 %, round-capped arc in the score colour with a 22 % glow,
/// an optional suggested range drawn ON the track at 28 %, an optional centre disc, any centre content.
struct ScoreRing<Center: View>: View {
    typealias State = ScoreRingState

    let value: Double
    let maxValue: Double
    let color: Color
    let size: CGFloat
    let lineWidth: CGFloat?
    let range: ClosedRange<Double>?
    let state: ScoreRingState
    let showsDisc: Bool
    private let center: Center

    @SwiftUI.State private var drawn: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme

    init(value: Double, maxValue: Double = 100, color: Color, size: CGFloat = 92, lineWidth: CGFloat? = nil,
         range: ClosedRange<Double>? = nil, state: ScoreRingState = .value, showsDisc: Bool = false,
         @ViewBuilder center: () -> Center) {
        self.value = value
        self.maxValue = maxValue
        self.color = color
        self.size = size
        self.lineWidth = lineWidth
        self.range = range
        self.state = state
        self.showsDisc = showsDisc
        self.center = center()
    }

    private var width: CGFloat { lineWidth ?? max(2, (size * 0.09).rounded()) }
    private var target: Double { maxValue > 0 ? min(1, max(0, value / maxValue)) : 0 }

    private var rangeFractions: (Double, Double)? {
        guard let range, maxValue > 0 else { return nil }
        let lo = min(1, max(0, range.lowerBound / maxValue))
        let hi = min(1, max(0, range.upperBound / maxValue))
        return hi > lo ? (lo, hi) : nil
    }

    var body: some View {
        ZStack {
            if showsDisc { disc }
            Circle().inset(by: width / 2).stroke(Theme.stroke, lineWidth: width)
            if let fractions = rangeFractions {
                Circle().inset(by: width / 2)
                    .trim(from: fractions.0, to: fractions.1)
                    .stroke(color.opacity(0.28), style: StrokeStyle(lineWidth: width, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
            }
            stateLayer
            center
        }
        .frame(width: size, height: size)
        .onAppear { draw(animated: true) }
        .onChange(of: value) { _, _ in draw(animated: true) }
        .onChange(of: state) { _, _ in draw(animated: false) }
        .accessibilityElement(children: .combine)
        .accessibilityValue(stateDescription)
    }

    @ViewBuilder private var stateLayer: some View {
        switch state {
        case .value: arc(fraction: drawn, opacity: 1, glow: true)
        case .dimmed: arc(fraction: drawn, opacity: 0.35, glow: false)
        case .ghost: EmptyView()
        case .calibrating: CalibratingSweep()
        }
    }

    private func arc(fraction: Double, opacity: Double, glow: Bool) -> some View {
        let shape = Circle().inset(by: width / 2).trim(from: 0, to: fraction)
        let style = StrokeStyle(lineWidth: width, lineCap: .round)
        return ZStack {
            if glow {
                shape.stroke(color.opacity(0.22), style: style)
                    .blur(radius: width * 0.45)
            }
            shape.stroke(color.opacity(opacity), style: style)
        }
        .rotationEffect(.degrees(-90))
    }

    private var disc: some View {
        let inset = width + 3
        let tint = Theme.night.opacity(scheme == .light ? 0.62 : 0.38)
        return Circle().inset(by: inset)
            .fill(Material.ultraThin)
            .overlay(Circle().inset(by: inset).fill(tint))
    }

    private var stateDescription: Text {
        switch state {
        case .value, .dimmed: Text(verbatim: "")
        case .calibrating: Text("Calibrating")
        case .ghost: Text("No score yet")
        }
    }

    private func draw(animated: Bool) {
        guard state == .value || state == .dimmed else { return }
        if reduceMotion || !animated {
            drawn = target
        } else {
            withAnimation(.vRing) { drawn = target }
        }
    }
}

extension ScoreRing where Center == EmptyView {
    /// A ring with no centre content.
    init(value: Double, maxValue: Double = 100, color: Color, size: CGFloat = 92, lineWidth: CGFloat? = nil,
         range: ClosedRange<Double>? = nil, state: ScoreRingState = .value, showsDisc: Bool = false) {
        self.init(value: value, maxValue: maxValue, color: color, size: size, lineWidth: lineWidth,
                  range: range, state: state, showsDisc: showsDisc) { EmptyView() }
    }
}

/// The calibrating state: a thin 2 pt arc sweeping slowly (2.6 s), static under Reduce Motion / Low Power.
private struct CalibratingSweep: View {
    var body: some View {
        AmbientClock { seconds in
            Circle().inset(by: 1)
                .stroke(AngularGradient(stops: [.init(color: Theme.textPrimary.opacity(0), location: 0),
                                                .init(color: Theme.textPrimary.opacity(0), location: 0.7),
                                                .init(color: Theme.textPrimary.opacity(0.55), location: 1)],
                                        center: .center),
                        lineWidth: 2)
                .rotationEffect(.degrees(seconds.truncatingRemainder(dividingBy: 2.6) / 2.6 * 360))
        }
        .accessibilityHidden(true)
    }
}

#Preview("Dark") {
    HStack(spacing: 16) {
        ScoreRing(value: 84, color: Theme.sleep, showsDisc: true) { ScoreValueText(value: 84) }
        ScoreRing(value: 62, color: Theme.effort, range: 60...85) { ScoreValueText(value: 62) }
        ScoreRing(value: 0, color: Theme.thriving, state: .calibrating) {
            Text("2 of 4").font(.vCaption).foregroundStyle(Theme.textSecondary)
        }
    }
    .designPreview(.dark)
}

#Preview("Light") {
    HStack(spacing: 16) {
        ScoreRing(value: 78, color: Theme.thriving, showsDisc: true) { ScoreValueText(value: 78) }
        ScoreRing(value: 0, color: Theme.sleep, state: .ghost)
        ScoreRing(value: 40, color: Theme.effort, state: .dimmed) { ScoreValueText(value: 40) }
    }
    .designPreview(.light)
}
