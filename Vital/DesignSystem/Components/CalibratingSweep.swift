import SwiftUI

/// The calibrating state: a thin 2 pt arc sweeping slowly (2.6 s), static under Reduce Motion / Low Power.
struct CalibratingSweep: View {
    var body: some View {
        AmbientClock { seconds in
            Circle().inset(by: 1)
                .stroke(AngularGradient(stops: [.init(color: Theme.textPrimary.opacity(0), location: 0),
                                                .init(color: Theme.textPrimary.opacity(0), location: 0.7),
                                                .init(color: Theme.textPrimary.opacity(0.55), location: 1)],
                                        center: .center),
                        lineWidth: 2)
                .rotationEffect(.degrees(seconds.truncatingRemainder(dividingBy: 2.6) / 2.6 * 360))
        }
        .accessibilityHidden(true)
    }
}
