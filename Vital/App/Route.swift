import Foundation
import VitalCore

/// Pushes inside each tab's NavigationStack (see `MainTabView.destination(for:)`).
enum Route: Hashable {
    case recovery(Date)
    case sleep(Date)
    case effort(Date)
    case metric(MetricKind, Date)
    case healthMonitor(Date)
}
