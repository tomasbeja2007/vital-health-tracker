import SwiftUI
import VitalCore

/// Procedural mountain scene (Canvas port of `scripts/gen_art.py`): sky gradient, stars and moon at night,
/// horizon glow, five ridgelines with a valley mist band, a slow 40 s mist drift (static under
/// Reduce Motion / Low Power) and the Recovery band as a 10 % soft-light overlay.
/// Fills its frame like SVG `xMidYMid slice`. The fade into the base lives in `SceneHeader`.
struct SceneView: View {
    let timeOfDay: TimeOfDay
    let band: Band?
    let colorScheme: ColorScheme

    private let palette: ScenePalette
    private let geometry: SceneGeometry

    init(timeOfDay: TimeOfDay, band: Band?, colorScheme: ColorScheme) {
        self.timeOfDay = timeOfDay
        self.band = band
        self.colorScheme = colorScheme
        let palette = ScenePalette.palette(for: timeOfDay, dark: colorScheme != .light)
        self.palette = palette
        self.geometry = SceneGeometry(timeOfDay: timeOfDay, starCount: palette.stars, ridgeCount: palette.ridges.count)
    }

    var body: some View {
        let palette = self.palette
        let geometry = self.geometry
        ZStack {
            Canvas { context, size in
                SceneRenderer.draw(&context, size: size, palette: palette, geometry: geometry)
            }
            MistDrift(color: palette.mist)
            if let band {
                Rectangle()
                    .fill(Theme.color(for: band))
                    .opacity(0.10)
                    .blendMode(.softLight)
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// The drifting mist layer: ±6 % of the width, 40 s each way, eased (a sine over 80 s).
private struct MistDrift: View {
    let color: ArtRGB

    var body: some View {
        let color = self.color
        AmbientClock { seconds in
            let drift = sin(seconds * 2 * .pi / 80) * 0.06 * SceneGeometry.width
            Canvas { context, size in
                SceneRenderer.drawMistBlobs(&context, size: size, color: color, drift: drift)
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview("Dark") {
    ScrollView {
        VStack(spacing: 8) {
            ForEach(TimeOfDay.allCases, id: \.self) { time in
                SceneView(timeOfDay: time, band: .thriving, colorScheme: .dark).frame(height: 240)
            }
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Light") {
    ScrollView {
        VStack(spacing: 8) {
            ForEach(TimeOfDay.allCases, id: \.self) { time in
                SceneView(timeOfDay: time, band: .low, colorScheme: .light).frame(height: 240)
            }
        }
    }
    .preferredColorScheme(.light)
}
