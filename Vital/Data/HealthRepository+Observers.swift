import Foundation
import UIKit
import VitalCore
import WidgetKit

extension HealthRepository {
    /// Writes today's snapshot for the widgets and asks WidgetKit to reload.
    func writeSnapshot(_ report: DailyReport) {
        let snapshot = WidgetSnapshot(
            date: report.day,
            sleep: report.scores.sleep,
            recovery: report.scores.recovery,
            effort: report.scores.effort,
            band: report.recovery?.band.rawValue,
            headline: report.headline.headline,
            hrv: report.summary?.hrv?.value,
            restingHR: report.summary?.restingHeartRate,
            appearance: settings.appearance.rawValue,
            updatedAt: Date.now
        )
        try? WidgetSnapshotStore.write(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Appearance changed: re-stamp the stored snapshot so widgets switch theme too.
    func updateSnapshotAppearance() {
        guard var snapshot = WidgetSnapshotStore.read() else {
            WidgetCenter.shared.reloadAllTimelines()
            return
        }
        snapshot.appearance = settings.appearance.rawValue
        try? WidgetSnapshotStore.write(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Day rollover, time-zone and significant time changes rescore; unlocking retries a locked read.
    func startObservingClock() {
        let names: [Notification.Name] = [
            .NSCalendarDayChanged,
            .NSSystemTimeZoneDidChange,
            UIApplication.significantTimeChangeNotification,
            UIApplication.protectedDataDidBecomeAvailableNotification,
        ]
        let center = NotificationCenter.default
        let unlockName = UIApplication.protectedDataDidBecomeAvailableNotification
        observers = names.map { name in
            let isUnlock = name == unlockName
            return center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in await self.handleClockChange(isUnlock: isUnlock) }
            }
        }
    }

    func handleClockChange(isUnlock: Bool) async {
        if isUnlock {
            guard isHealthLocked else { return }
        } else {
            invalidateAll()
        }
        await refresh()
    }
}
