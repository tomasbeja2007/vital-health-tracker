import SwiftUI
import WidgetKit

/// Every widget reads the `WidgetSnapshot` the app writes into the App Group.
/// Nothing here touches HealthKit.
@main
struct VitalWidgetsBundle: WidgetBundle {
    var body: some Widget {
        RecoveryWidget()
        DailyWidget()
        LockRecoveryWidget()
        LockSummaryWidget()
    }
}

/// Widget kinds. Stable identifiers, never shown to people.
enum WidgetKind {
    static let recovery = "RecoveryWidget"
    static let daily = "DailyWidget"
    static let lockRecovery = "LockRecoveryWidget"
    static let lockSummary = "LockSummaryWidget"
}

/// Home Screen, small: the Recovery ring, the score and the band word.
struct RecoveryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.recovery, provider: SnapshotProvider()) { entry in
            RecoveryWidgetView(entry: entry)
        }
        .configurationDisplayName("Recovery")
        .description("Today's Recovery score and how it sits for you.")
        .supportedFamilies([.systemSmall])
    }
}

/// Home Screen, medium: Sleep, Recovery and Effort rings with today's headline.
struct DailyWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.daily, provider: SnapshotProvider()) { entry in
            DailyWidgetView(entry: entry)
        }
        .configurationDisplayName("Today")
        .description("Sleep, Recovery and Effort at a glance, with today's headline.")
        .supportedFamilies([.systemMedium])
    }
}

/// Lock Screen, circular: the Recovery gauge.
struct LockRecoveryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.lockRecovery, provider: SnapshotProvider()) { entry in
            LockRecoveryView(entry: entry)
        }
        .configurationDisplayName("Recovery gauge")
        .description("Your Recovery score on the Lock Screen.")
        .supportedFamilies([.accessoryCircular])
    }
}

/// Lock Screen, rectangular: Recovery, Sleep and Effort as three short lines.
struct LockSummaryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.lockSummary, provider: SnapshotProvider()) { entry in
            LockSummaryView(entry: entry)
        }
        .configurationDisplayName("Daily summary")
        .description("Recovery, Sleep and Effort on the Lock Screen.")
        .supportedFamilies([.accessoryRectangular])
    }
}
