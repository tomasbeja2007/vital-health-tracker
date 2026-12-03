import Foundation
import UserNotifications
import VitalCore

/// Notification copy: warm, short, second person, tied to the user's own numbers. No "!".
enum NotificationCopy {
    static func morning(_ report: DailyReport) -> UNMutableNotificationContent {
        let content = base(title: String(localized: "Good morning"))
        if let recovery = report.recovery {
            let score = recovery.score
            content.body = switch recovery.band {
            case .thriving: String(localized: "Your Recovery is \(score)%. Thriving day ahead.")
            case .steady: String(localized: "Your Recovery is \(score)%. Steady day ahead.")
            case .low: String(localized: "Your Recovery is \(score)%. A gentler day ahead.")
            }
        } else if let sleep = report.sleep {
            content.body = String(localized: "Last night is in. Your Sleep score is \(sleep.score)%.")
        } else {
            content.body = String(localized: "Last night is in. Your sleep summary is ready.")
        }
        return content
    }

    static func fallback() -> UNMutableNotificationContent {
        let content = base(title: String(localized: "Your morning summary"))
        content.body = String(localized: "Your scores for today are waiting in \(Brand.name).")
        return content
    }

    static func bedtime(time: String, need: String) -> UNMutableNotificationContent {
        let content = base(title: String(localized: "Time to wind down"))
        content.body = String(localized: "Your suggested bedtime is \(time). Easing off now makes room for the \(need) of sleep you need.")
        return content
    }

    static func weekly() -> UNMutableNotificationContent {
        let content = base(title: String(localized: "Your week in \(Brand.name)"))
        content.body = String(localized: "Seven days of sleep, recovery and effort, gathered in one calm view.")
        return content
    }

    private static func base(title: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.sound = .default
        content.threadIdentifier = "vital"
        return content
    }
}
