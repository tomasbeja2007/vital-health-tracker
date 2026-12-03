import SwiftUI
import VitalCore

/// Today's full-bleed header: the procedural scene for the time of day (Light/Dark variant from the
/// environment), the Recovery band at 10 %, fading into `Theme.night` over its bottom 30 %.
/// `enabled == false` (Settings → Scenes off) shows the quiet teal bloom instead. Height 392 by default;
/// place it at the top with `.ignoresSafeArea(edges: .top)`.
struct SceneHeader: View {
    let timeOfDay: TimeOfDay
    let band: Band?
    let enabled: Bool
    var height: CGFloat = 392

    @Environment(\.colorScheme) private var scheme

    init(timeOfDay: TimeOfDay, band: Band?, enabled: Bool = true, height: CGFloat = 392) {
        self.timeOfDay = timeOfDay
        self.band = band
        self.enabled = enabled
        self.height = height
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if enabled {
                SceneView(timeOfDay: timeOfDay, band: band, colorScheme: scheme)
                    .transition(.opacity)
            } else {
                ScreenBackground()
            }
            LinearGradient(colors: [Theme.night.opacity(0), Theme.night], startPoint: .top, endPoint: .bottom)
                .frame(height: height * 0.30)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipped()
        .animation(.vSheet, value: timeOfDay)
        .accessibilityHidden(true)
    }
}

#Preview("Dark") {
    VStack(spacing: 0) {
        SceneHeader(timeOfDay: .dawn, band: .thriving)
        Spacer()
    }
    .ignoresSafeArea()
    .background(Theme.night)
    .preferredColorScheme(.dark)
}

#Preview("Light") {
    VStack(spacing: 0) {
        SceneHeader(timeOfDay: .dusk, band: .steady)
        Spacer()
    }
    .ignoresSafeArea()
    .background(Theme.night)
    .preferredColorScheme(.light)
}
