import SwiftUI
import Combine

extension Animation {
    /// Interactive presses: snappy 0.25 s (scale to 0.97).
    static var vPress: Animation { .snappy(duration: 0.25) }
    /// Ring draws: spring(response 0.9, damping 0.82).
    static var vRing: Animation { .spring(response: 0.9, dampingFraction: 0.82) }
    /// Screen and sheet transitions.
    static var vSheet: Animation { .smooth }
    /// Onboarding lines.
    static var vLine: Animation { .easeOut(duration: 0.45) }
}

/// Supplies whether continuous ambient motion (orb swirl, scene mist, calibrating sweep, shimmer)
/// may run: off under Reduce Motion and Low Power Mode.
struct AmbientMotion<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    private let content: (Bool) -> Content

    init(@ViewBuilder content: @escaping (Bool) -> Content) {
        self.content = content
    }

    var body: some View {
        content(!reduceMotion && !lowPower)
            .onReceive(
                NotificationCenter.default
                    .publisher(for: Notification.Name.NSProcessInfoPowerStateDidChange)
                    .receive(on: DispatchQueue.main)
            ) { _ in
                lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
    }
}

/// A clock that drives a continuous animation, paused when ambient motion is not allowed.
/// `content` receives seconds since the reference date (or 0 when paused).
struct AmbientClock<Content: View>: View {
    private let content: (Double) -> Content

    init(@ViewBuilder content: @escaping (Double) -> Content) {
        self.content = content
    }

    var body: some View {
        AmbientMotion { allowed in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !allowed)) { timeline in
                content(allowed ? timeline.date.timeIntervalSinceReferenceDate : 0)
            }
        }
    }
}
