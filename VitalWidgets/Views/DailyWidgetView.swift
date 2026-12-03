import SwiftUI
import WidgetKit
import VitalCore

/// systemMedium: Sleep, Recovery and Effort rings, the serif headline, and a vitals footer row.
struct DailyWidgetView: View {
    let entry: SnapshotEntry

    var body: some View {
        content
            .vHomeWidgetChrome(appearance: entry.snapshot?.appearance)
    }

    @ViewBuilder private var content: some View {
        if let snapshot = entry.scores {
            DailyMediumContent(snapshot: snapshot)
        } else {
            WidgetEmptyMessage()
        }
    }
}

private struct DailyMediumContent: View {
    let snapshot: WidgetSnapshot

    private var recoveryColor: Color {
        WidgetCopy.recoveryBand(snapshot).map { Theme.color(for: $0) } ?? Theme.textTertiary
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                DailyRingColumn(title: "Sleep", score: snapshot.sleep, color: Theme.sleep)
                DailyRingColumn(title: "Recovery", score: snapshot.recovery, color: recoveryColor)
                DailyRingColumn(title: "Effort", score: snapshot.effort, color: Theme.effort)
                Text(snapshot.headline)
                    .font(.vSerif(16))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(4)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 4)
            }
            Rectangle()
                .fill(Theme.stroke)
                .frame(height: 1)
                .accessibilityHidden(true)
            DailyFooter(snapshot: snapshot)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct DailyRingColumn: View {
    let title: LocalizedStringKey
    let score: Int?
    let color: Color

    private var progress: Double? { score.map { Double($0) / 100 } }

    var body: some View {
        VStack(spacing: 6) {
            WidgetRing(progress: progress, color: color, size: 56, lineWidth: 6) {
                if let score {
                    WidgetScoreText(value: score, size: 15)
                } else {
                    WidgetPendingMark(size: 15)
                }
            }
            Text(title)
                .vWidgetLabel(size: 9)
        }
        .frame(width: 62)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: Text {
        if let score {
            Text("\(Text(title)) \(score) percent")
        } else {
            Text("\(Text(title)) not available yet")
        }
    }
}

private struct DailyFooter: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        HStack(spacing: 0) {
            if let hrv = snapshot.hrv {
                FooterMetric(label: "HRV", value: Text("\(Int(hrv.rounded())) ms"))
                Spacer(minLength: 8)
            }
            if let restingHR = snapshot.restingHR {
                FooterMetric(label: "Resting HR", value: Text("\(Int(restingHR.rounded())) bpm"))
                Spacer(minLength: 8)
            }
            Text("Updated \(snapshot.updatedAt, format: .dateTime.hour().minute())")
                .foregroundStyle(Theme.textSecondary)
        }
        .font(.vCaption)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }
}

private struct FooterMetric: View {
    let label: LocalizedStringKey
    let value: Text

    var body: some View {
        HStack(spacing: 4) {
            Text(label)
                .foregroundStyle(Theme.textSecondary)
            value
                .fontWeight(.semibold)
                .foregroundStyle(Theme.textPrimary)
        }
    }
}

#Preview("Today", as: .systemMedium) {
    DailyWidget()
} timeline: {
    SnapshotEntry.thriving
    SnapshotEntry.steady
    SnapshotEntry.low
}

#Preview("Light", as: .systemMedium) {
    DailyWidget()
} timeline: {
    SnapshotEntry.light
}

#Preview("Empty", as: .systemMedium) {
    DailyWidget()
} timeline: {
    SnapshotEntry.empty
    SnapshotEntry.pending
}
