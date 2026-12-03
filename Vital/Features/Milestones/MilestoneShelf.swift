import SwiftUI
import VitalCore

/// Horizontal shelf of milestone stones. Locked stones are dim and uncut with their progress.
struct MilestoneShelf: View {
    let states: [MilestoneState]
    let onSelect: (MilestoneState) -> Void

    init(states: [MilestoneState], onSelect: @escaping (MilestoneState) -> Void) {
        self.states = states
        self.onSelect = onSelect
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 12) {
                ForEach(states) { state in
                    MilestoneShelfItem(state: state) { onSelect(state) }
                }
            }
            .fixedSize(horizontal: false, vertical: true) // equal-height tiles, shelf never grows to fill
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}

private struct MilestoneShelfItem: View {
    let state: MilestoneState
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var percent: Int { Int((min(max(state.progress.fraction, 0), 1) * 100).rounded()) }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                MilestoneStone(kind: state.kind, unlocked: state.unlockedOn != nil, size: 64)
                Text(MilestoneCopy.shortTitle(state.kind))
                    .font(.vCaption.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                caption
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 8)
            .frame(width: dynamicTypeSize.isAccessibilitySize ? 150 : 104)
            .frame(maxHeight: .infinity, alignment: .top)
            .glassCard(radius: Theme.Radius.tile)
            .contentShape(.rect(cornerRadius: Theme.Radius.tile, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(MilestoneCopy.shortTitle(state.kind)))
        .accessibilityValue(accessibilityValue)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var caption: some View {
        if let date = state.unlockedOn {
            Text(date.formatted(.dateTime.month(.abbreviated).day()))
        } else {
            Text("\(percent)%")
        }
    }

    private var accessibilityValue: Text {
        if let date = state.unlockedOn {
            return Text("Found \(date.formatted(date: .abbreviated, time: .omitted))")
        }
        return Text("Locked, \(percent) percent of the way")
    }
}

#Preview("Shelf") {
    let states = MilestoneKind.allCases.enumerated().map { index, kind in
        MilestoneState(kind: kind, unlockedOn: index < 2 ? Date.now : nil,
                       progress: MilestoneEvaluator.progress(kind, nights: [], days: [], recoveryScores: [:], calendar: .current))
    }
    MilestoneShelf(states: states, onSelect: { _ in })
        .padding(.vertical)
        .vScreenBackground()
        .previewServices()
}
