import SwiftUI
import VitalCore

/// The Vitality orb. `.alive`: iridescent swirl (teal when high, toward peach when low), halo in the band
/// colour. `.calibrating`: a slow breath. `.dim`: desaturated stone grey (no data).
struct VitalityOrb: View {
    enum State: Sendable, Hashable { case alive, dim, calibrating }

    let value: Int?
    let band: Band?
    let state: VitalityOrb.State
    let size: CGFloat

    init(value: Int?, band: Band?, state: VitalityOrb.State = .alive, size: CGFloat = 60) {
        self.value = value
        self.band = band
        self.state = state
        self.size = size
    }

    private var glow: Color {
        if state == .dim { return Theme.textTertiary }
        return band.map { Theme.color(for: $0) } ?? Theme.thriving
    }

    private var mode: VitalityOrbArt.Mode {
        switch state {
        case .alive: .alive
        case .dim: .dim
        case .calibrating: .calibrating
        }
    }

    var body: some View {
        VitalityOrbArt(size: size, vitality: value, glow: glow, mode: mode)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Vitality"))
            .accessibilityValue(accessibilityText)
    }

    private var accessibilityText: Text {
        switch state {
        case .dim: Text("No data yet")
        case .calibrating: Text("Calibrating")
        case .alive: value.map { Text(verbatim: String($0)) } ?? Text("No score yet")
        }
    }
}

/// A milestone crystal: unlocked = the faceted, coloured stone; locked = rough grey, dimmed, no glow.
struct MilestoneStone: View {
    let kind: MilestoneKind
    let unlocked: Bool
    let size: CGFloat

    init(kind: MilestoneKind, unlocked: Bool, size: CGFloat = 96) {
        self.kind = kind
        self.unlocked = unlocked
        self.size = size
    }

    var body: some View {
        MilestoneStoneView(kind: kind, unlocked: unlocked, size: size)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(unlocked ? Text("Milestone stone, unlocked") : Text("Milestone stone, locked"))
    }
}

#Preview("Dark") {
    HStack(spacing: 24) {
        VitalityOrb(value: 81, band: .thriving)
        VitalityOrb(value: 38, band: .low, size: 88)
        VitalityOrb(value: nil, band: nil, state: .dim)
        MilestoneStone(kind: .firstNight, unlocked: true, size: 60)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    HStack(spacing: 24) {
        VitalityOrb(value: nil, band: nil, state: .calibrating)
        VitalityOrb(value: 64, band: .steady, size: 88)
        MilestoneStone(kind: .thirtyDays, unlocked: false, size: 60)
    }
    .designPreview(.light)
}
