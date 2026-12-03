import SwiftUI
import VitalCore

/// A faceted milestone crystal from the asset catalog (vector SVG). Locked = the rough, uncut grey
/// version of the same stone, dimmed, no glow.
struct MilestoneStoneView: View {
    let kind: MilestoneKind
    let unlocked: Bool
    let size: CGFloat

    init(kind: MilestoneKind, unlocked: Bool, size: CGFloat) {
        self.kind = kind
        self.unlocked = unlocked
        self.size = size
    }

    static func slug(for kind: MilestoneKind) -> String {
        switch kind {
        case .firstNight: "first-night"
        case .sevenBedtimes: "seven-bedtimes"
        case .thirtyDays: "thirty-days"
        case .thrivingWeek: "thriving-week"
        case .hundredKSteps: "hundred-k-steps"
        case .hrvHigh: "hrv-high"
        }
    }

    static func assetName(for kind: MilestoneKind, unlocked: Bool) -> String {
        unlocked ? "stone-\(slug(for: kind))" : "stone-\(slug(for: kind))-locked"
    }

    var body: some View {
        Image(Self.assetName(for: kind, unlocked: unlocked))
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .opacity(unlocked ? 1 : 0.6)
            .accessibilityHidden(true)
    }
}

#Preview("Dark") {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 96))]) {
        ForEach(MilestoneKind.allCases) { kind in
            MilestoneStoneView(kind: kind, unlocked: kind != .hrvHigh, size: 96)
        }
    }
    .designPreview(.dark)
}

#Preview("Light") {
    HStack {
        MilestoneStoneView(kind: .firstNight, unlocked: true, size: 96)
        MilestoneStoneView(kind: .thirtyDays, unlocked: false, size: 96)
    }
    .designPreview(.light)
}
