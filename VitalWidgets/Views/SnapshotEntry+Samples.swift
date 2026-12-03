import Foundation
import VitalCore

/// Demo entries for widget previews.
extension SnapshotEntry {
    nonisolated static func sample(
        recovery: Int?, sleep: Int?, effort: Int?,
        headline: String = "Plenty in the tank today.",
        appearance: String = "dark"
    ) -> SnapshotEntry {
        var snapshot = WidgetSnapshot.placeholder
        snapshot.date = .now
        snapshot.updatedAt = .now
        snapshot.recovery = recovery
        snapshot.sleep = sleep
        snapshot.effort = effort
        snapshot.band = recovery.map { Band(score: $0).rawValue }
        snapshot.headline = headline
        snapshot.hrv = 62
        snapshot.restingHR = 52
        snapshot.appearance = appearance
        return SnapshotEntry(date: .now, snapshot: snapshot, isCurrent: true)
    }

    nonisolated static var thriving: SnapshotEntry { sample(recovery: 78, sleep: 84, effort: 62) }
    nonisolated static var steady: SnapshotEntry {
        sample(recovery: 52, sleep: 71, effort: 38, headline: "A steady base for a moderate day.")
    }
    nonisolated static var low: SnapshotEntry {
        sample(recovery: 28, sleep: 46, effort: 12, headline: "An easier day would suit you.")
    }
    nonisolated static var light: SnapshotEntry { sample(recovery: 78, sleep: 84, effort: 62, appearance: "light") }
    nonisolated static var pending: SnapshotEntry { sample(recovery: nil, sleep: nil, effort: 9) }
    nonisolated static var empty: SnapshotEntry { SnapshotEntry(date: .now, snapshot: nil, isCurrent: false) }
}
