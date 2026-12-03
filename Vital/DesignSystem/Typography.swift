import SwiftUI

/// Type tokens (sizes are the approved mock-up sizes: the brief scale ×0.86).
/// Serif = feelings (headlines, insight titles). Condensed = measurements. SF = everything else.
/// UI tokens map to Dynamic Type text styles; metric fonts are fixed so rings never overflow
/// (labels around them wrap instead). Compiled into the widget extension too.
extension Font {
    private nonisolated static let serifName = "InstrumentSerif-Regular"

    /// Instrument Serif 29 — onboarding lines, paywall title, milestone reveal.
    nonisolated static var vDisplay: Font { .custom(serifName, size: 29, relativeTo: .largeTitle) }
    /// Instrument Serif 22 — daily headline, Trends story, detail insights.
    nonisolated static var vHeadline: Font { .custom(serifName, size: 22, relativeTo: .title2) }
    /// SF 17 semibold — sheet and section titles.
    nonisolated static var vTitle: Font { .headline }
    /// SF 15 — copy.
    nonisolated static var vBody: Font { .subheadline }
    /// SF 13 — baselines, footnotes.
    nonisolated static var vCaption: Font { .footnote }
    /// SF 12 semibold — use with `.vLabelStyle()`.
    nonisolated static var vLabel: Font { .caption.weight(.semibold) }
    /// SF condensed bold 55, monospaced digits — detail ring centres.
    nonisolated static var vMetricXL: Font { vMetric(55) }
    /// SF condensed bold 38 — Today rings.
    nonisolated static var vMetricL: Font { vMetric(38) }
    /// SF condensed bold 24 — rows, tiles.
    nonisolated static var vMetricM: Font { vMetric(24) }
    /// SF light 48 — Vitals card numbers.
    nonisolated static var vVitalNumber: Font { .system(size: 48, weight: .light).monospacedDigit() }

    /// SF Pro condensed bold with monospaced digits at a fixed size.
    nonisolated static func vMetric(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold).width(.condensed).monospacedDigit()
    }

    /// Instrument Serif at a size, scaling with Dynamic Type relative to `.title`.
    nonisolated static func vSerif(_ size: CGFloat) -> Font {
        .custom(serifName, size: size, relativeTo: .title)
    }
}

extension View {
    /// Uppercase, semibold 12 pt, tracked +1.2 — ring labels, status words, section headers.
    func vLabelStyle() -> some View {
        self.font(.vLabel)
            .textCase(.uppercase)
            .tracking(1.2)
    }
}
