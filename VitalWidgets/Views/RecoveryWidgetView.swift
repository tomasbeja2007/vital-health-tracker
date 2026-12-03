import SwiftUI
import WidgetKit
import VitalCore

/// systemSmall: "RECOVERY" label, the Recovery ring with the score, and the band word.
struct RecoveryWidgetView: View {
    let entry: SnapshotEntry

    var body: some View {
        content
            .vHomeWidgetChrome(appearance: entry.snapshot?.appearance)
    }

    @ViewBuilder private var content: some View {
        if let score = entry.recovery, let snapshot = entry.snapshot {
            RecoverySmallContent(score: score, band: WidgetCopy.recoveryBand(snapshot) ?? Band(score: score))
        } else {
            WidgetEmptyMessage()
        }
    }
}

private struct RecoverySmallContent: View {
    let score: Int
    let band: Band

    private var bandColor: Color { Theme.color(for: band) }
    private var bandWord: LocalizedStringKey { WidgetCopy.bandWord(band) }

    var body: some View {
        VStack(spacing: 6) {
            Text("Recovery")
                .vWidgetLabel(size: 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            WidgetRing(progress: Double(score) / 100, color: bandColor, size: 80, lineWidth: 9) {
                WidgetScoreText(value: score, size: 24)
            }
            Text(bandWord)
                .vWidgetLabel(size: 11, color: bandColor)
                .widgetAccentable()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Recovery \(score) percent, \(Text(bandWord))"))
    }
}

#Preview("Thriving", as: .systemSmall) {
    RecoveryWidget()
} timeline: {
    SnapshotEntry.thriving
    SnapshotEntry.steady
    SnapshotEntry.low
}

#Preview("Light", as: .systemSmall) {
    RecoveryWidget()
} timeline: {
    SnapshotEntry.light
}

#Preview("Empty", as: .systemSmall) {
    RecoveryWidget()
} timeline: {
    SnapshotEntry.empty
    SnapshotEntry.pending
}
