import SwiftUI
import WidgetKit

/// accessoryRectangular: "Recovery 78%" / "Sleep 84%" / "Effort 62%".
/// Uses system text styles and hierarchical styles, as the Lock Screen renders them in vibrant mode.
struct LockSummaryView: View {
    let entry: SnapshotEntry

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .containerBackground(for: .widget) { AccessoryWidgetBackground() }
    }

    @ViewBuilder private var content: some View {
        if let snapshot = entry.scores {
            LockSummaryLines(snapshot: snapshot)
        } else {
            VStack(alignment: .leading, spacing: 1) {
                Text("Today")
                    .font(.headline)
                    .widgetAccentable()
                Text("Open \(Brand.name) to see today's scores.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
    }
}

private struct LockSummaryLines: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            recoveryLine
                .font(.headline)
                .widgetAccentable()
            sleepLine
                .font(.subheadline)
            effortLine
                .font(.subheadline)
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private var recoveryLine: Text {
        if let value = snapshot.recovery { Text("Recovery \(value)%") } else { Text("Recovery pending") }
    }

    private var sleepLine: Text {
        if let value = snapshot.sleep { Text("Sleep \(value)%") } else { Text("Sleep pending") }
    }

    private var effortLine: Text {
        if let value = snapshot.effort { Text("Effort \(value)%") } else { Text("Effort pending") }
    }
}

#Preview("Summary", as: .accessoryRectangular) {
    LockSummaryWidget()
} timeline: {
    SnapshotEntry.thriving
    SnapshotEntry.pending
    SnapshotEntry.empty
}
