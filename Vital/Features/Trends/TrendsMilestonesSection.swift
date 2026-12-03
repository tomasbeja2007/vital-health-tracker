import SwiftUI
import VitalCore

/// A milestone being revealed full screen.
nonisolated struct TrendsRevealItem: Identifiable, Hashable, Sendable {
    let kind: MilestoneKind
    let unlockedOn: Date
    var id: String { kind.rawValue }
}

/// "MILESTONES · n of 6 found" + the shelf. Only unlocked stones open the reveal.
struct TrendsMilestonesSection: View {
    let states: [MilestoneState]
    @Binding var reveal: TrendsRevealItem?

    private var found: Int { states.filter { $0.unlockedOn != nil }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            HStack(alignment: .firstTextBaseline) {
                Text("Milestones")
                    .vLabelStyle()
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Space.s)
                Text("\(found) of \(MilestoneKind.allCases.count) found")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Theme.margin)
            MilestoneShelf(states: states) { selection in
                open(selection)
            }
        }
    }

    /// Locked stones stay on the shelf; unlocked ones open the full-screen reveal.
    private func open(_ state: MilestoneState) {
        guard let date = state.unlockedOn else { return }
        reveal = TrendsRevealItem(kind: state.kind, unlockedOn: date)
    }
}
