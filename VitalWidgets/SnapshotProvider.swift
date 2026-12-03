import Foundation
import WidgetKit

/// One timeline entry: the snapshot the app last wrote, and whether it belongs to the entry's day.
nonisolated struct SnapshotEntry: TimelineEntry, Sendable {
    let date: Date
    let snapshot: WidgetSnapshot?
    /// False when the snapshot is from an earlier day; the widget then asks to open the app
    /// instead of showing yesterday's scores as today's.
    let isCurrent: Bool

    /// Today's snapshot, if it holds at least one score.
    var scores: WidgetSnapshot? {
        guard isCurrent, let snapshot else { return nil }
        let hasAny = snapshot.sleep != nil || snapshot.recovery != nil || snapshot.effort != nil
        return hasAny ? snapshot : nil
    }

    /// Today's Recovery score, if there is one.
    var recovery: Int? { isCurrent ? snapshot?.recovery : nil }
}

/// Reads the App Group snapshot. Never queries HealthKit.
nonisolated struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: TimelineProviderContext) -> SnapshotEntry {
        SnapshotEntry(date: .now, snapshot: .placeholder, isCurrent: true)
    }

    func getSnapshot(in context: TimelineProviderContext, completion: @escaping (SnapshotEntry) -> Void) {
        let now = Date.now
        let entry = Self.entry(at: now, stored: WidgetSnapshotStore.read(), calendar: .current)
        if context.isPreview && entry.scores == nil {
            // Widget gallery: show what the widget looks like on a good morning.
            completion(placeholder(in: context))
        } else {
            completion(entry)
        }
    }

    func getTimeline(in context: TimelineProviderContext, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let now = Date.now
        let calendar = Calendar.current
        let stored = WidgetSnapshotStore.read()
        var entries = [Self.entry(at: now, stored: stored, calendar: calendar)]
        // At midnight the stored scores stop being today's, even if the refresh runs late.
        let today = calendar.startOfDay(for: now)
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) {
            entries.append(Self.entry(at: tomorrow, stored: stored, calendar: calendar))
        }
        let refresh = Self.nextHour(after: now, calendar: calendar)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }

    static func entry(at date: Date, stored: WidgetSnapshot?, calendar: Calendar) -> SnapshotEntry {
        let isCurrent = stored.map { calendar.isDate($0.date, inSameDayAs: date) } ?? false
        return SnapshotEntry(date: date, snapshot: stored, isCurrent: isCurrent)
    }

    /// Top of the next hour, via Calendar so DST changes are respected.
    static func nextHour(after date: Date, calendar: Calendar) -> Date {
        let topOfHour = DateComponents(minute: 0, second: 0)
        if let next = calendar.nextDate(after: date, matching: topOfHour, matchingPolicy: .nextTime) {
            return next
        }
        return calendar.date(byAdding: .hour, value: 1, to: date) ?? date.addingTimeInterval(3600)
    }
}
