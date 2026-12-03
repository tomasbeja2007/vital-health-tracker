import Foundation
import UserNotifications
import VitalCore

/// Local notifications only: morning scores (~15 min after the detected wake, with a 09:30 fallback),
/// a bedtime nudge 30 min before the suggested bedtime, and a Sunday 18:00 weekly recap.
/// All triggers are calendar components, so they stay correct across DST changes.
final class NotificationScheduler {
    static let shared = NotificationScheduler()

    enum ID {
        static let morning = "vital.morning"
        static let fallback = "vital.morning.fallback"
        static let bedtime = "vital.bedtime"
        static let weekly = "vital.weekly"
    }

    private enum Keys {
        static let morningDay = "notifications.morningScheduledDay"
        static let fallbackDay = "notifications.fallbackScheduledDay"
    }

    private let center = UNUserNotificationCenter.current()
    private let defaults = UserDefaults.standard

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func reschedule(settings: AppSettings, report: DailyReport?) async {
        center.removePendingNotificationRequests(withIdentifiers: [ID.fallback, ID.bedtime, ID.weekly])
        if !settings.morningNotification {
            center.removePendingNotificationRequests(withIdentifiers: [ID.morning])
        }
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional || status == .ephemeral else { return }
        let calendar = Calendar.current
        let now = Date.now
        if settings.morningNotification {
            await scheduleMorning(report: report, now: now, calendar: calendar)
        }
        if settings.bedtimeNotification, let bedtime = report?.bedtime {
            await scheduleBedtime(bedtime, now: now, calendar: calendar)
        }
        if settings.weeklyRecap {
            await add(ID.weekly, content: NotificationCopy.weekly(),
                      components: DateComponents(hour: 18, minute: 0, weekday: 1), repeats: true)
        }
    }

    private func scheduleMorning(report: DailyReport?, now: Date, calendar: Calendar) async {
        let today = calendar.startOfDay(for: now)
        let fallbackToday = DayMath.date(on: today, hour: 9, minute: 30, calendar: calendar)
        let fallbackFired = (defaults.object(forKey: Keys.fallbackDay) as? Date) == today && now >= fallbackToday
        var realScheduled = (defaults.object(forKey: Keys.morningDay) as? Date) == today

        if !realScheduled, !fallbackFired, let report, report.day == today, !report.nightPending, let night = report.night {
            let target = max(night.wakeTime.addingTimeInterval(15 * 60), now.addingTimeInterval(60))
            if target < DayMath.date(on: today, hour: 11, minute: 0, calendar: calendar) {
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: target)
                await add(ID.morning, content: NotificationCopy.morning(report), components: components, repeats: false)
                defaults.set(today, forKey: Keys.morningDay)
                realScheduled = true
            }
        }

        let fallbackDay = (realScheduled || fallbackFired || now >= fallbackToday)
            ? DayMath.adding(days: 1, to: today, calendar: calendar) : today
        var components = calendar.dateComponents([.year, .month, .day], from: fallbackDay)
        components.hour = 9
        components.minute = 30
        await add(ID.fallback, content: NotificationCopy.fallback(), components: components, repeats: false)
        defaults.set(fallbackDay, forKey: Keys.fallbackDay)
    }

    private func scheduleBedtime(_ bedtime: BedtimeSuggestion, now: Date, calendar: Calendar) async {
        let nudge = ((bedtime.bedtimeMinutes - 30) % 1440 + 1440) % 1440
        let bedtimeDate = DayMath.date(on: now, minutesFromMidnight: bedtime.bedtimeMinutes, calendar: calendar)
        let content = NotificationCopy.bedtime(time: bedtimeDate.formatted(date: .omitted, time: .shortened),
                                               need: VitalFormat.duration(minutes: Double(bedtime.needMinutes)))
        await add(ID.bedtime, content: content,
                  components: DateComponents(hour: nudge / 60, minute: nudge % 60), repeats: true)
    }

    private func add(_ id: String, content: UNMutableNotificationContent, components: DateComponents, repeats: Bool) async {
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
