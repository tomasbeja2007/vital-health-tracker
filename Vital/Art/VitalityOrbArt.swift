import SwiftUI

/// The pearl-grey sphere: layered gradients, an 8 s angular swirl of greys masked to the sphere, a Fresnel
/// rim, a soft specular and a small halo in `glow` (22 %). Brighter silver when Vitality is high, deeper
/// graphite when it is low.
struct VitalityOrbArt: View {
    enum Mode: Sendable, Hashable { case alive, dim, calibrating }

    let size: CGFloat
    let vitality: Int?
    let glow: Color
    let mode: Mode

    @Environment(\.colorScheme) private var scheme

    init(size: CGFloat, vitality: Int?, glow: Color, mode: Mode) {
        self.size = size
        self.vitality = vitality
        self.glow = glow
        self.mode = mode
    }

    var body: some View {
        Group {
            if mode == .dim {
                sphere(seconds: 0)
            } else {
                AmbientClock { seconds in sphere(seconds: seconds) }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func sphere(seconds: Double) -> some View {
        let palette = mode == .dim ? OrbPalette.dim : OrbPalette.forVitality(vitality)
        let rotation = mode == .dim ? 0 : seconds.truncatingRemainder(dividingBy: 8) / 8 * 360
        let breath = mode == .calibrating ? (1 - cos(seconds * 2 * .pi / 3.2)) / 2 : 0
        return ZStack {
            halo
            core(palette: palette, rotation: rotation)
        }
        .scaleEffect(1 - 0.06 * breath)
        .opacity(1 - 0.25 * breath)
    }

    private var halo: some View {
        Circle()
            .fill(RadialGradient(colors: [glow.opacity(0.22), glow.opacity(0)], center: .center,
                                 startRadius: size * 0.33, endRadius: size * 0.77))
            .frame(width: size * 1.56, height: size * 1.56)
            .opacity(mode == .dim ? 0.15 / 0.22 : 1)
    }

    private func core(palette: OrbPalette, rotation: Double) -> some View {
        let dim = mode == .dim
        return ZStack {
            Circle().fill(palette.base.color)
            swirl(palette: palette)
                .frame(width: size * 1.24, height: size * 1.24)
                .blur(radius: size * (dim ? 0.09 : 0.045))
                .rotationEffect(.degrees(rotation))
                .saturation(dim ? 0 : 1)
                .brightness(dim ? -0.12 : 0)
            shade
            specular.opacity(dim ? 0.4 : 1)
            fresnel
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .shadow(color: Theme.deepNight.opacity(scheme == .light ? 0.14 : 0), radius: size * 0.08, x: 0, y: size * 0.04)
    }

    private func swirl(palette: OrbPalette) -> some View {
        let o1 = palette.highlight.color
        let o2 = palette.base.color
        let o3 = palette.sheen.color
        return AngularGradient(stops: [.init(color: o1, location: 0), .init(color: o1, location: 40.0 / 360),
                                       .init(color: o2, location: 120.0 / 360), .init(color: o3, location: 190.0 / 360),
                                       .init(color: o3, location: 220.0 / 360), .init(color: o2, location: 290.0 / 360),
                                       .init(color: o1, location: 1)],
                               center: UnitPoint(x: 0.46, y: 0.54), angle: .degrees(110))
    }

    private var shade: some View {
        let ink = ArtRGB.shadeInk
        return Circle().fill(RadialGradient(stops: [.init(color: ArtRGB.white.opacity(0.10), location: 0),
                                                    .init(color: ink.opacity(0), location: 0.45),
                                                    .init(color: ink.opacity(scheme == .light ? 0.36 : 0.30), location: 0.82),
                                                    .init(color: ink.opacity(scheme == .light ? 0.62 : 0.55), location: 1)],
                                            center: UnitPoint(x: 0.38, y: 0.32), startRadius: 0, endRadius: size * 0.72))
    }

    private var specular: some View {
        Ellipse()
            .fill(RadialGradient(stops: [.init(color: ArtRGB.white.opacity(0.62), location: 0),
                                         .init(color: ArtRGB.white.opacity(0.28), location: 0.6),
                                         .init(color: ArtRGB.white.opacity(0), location: 1)],
                                 center: .center, startRadius: 0, endRadius: size * 0.09))
            .frame(width: size * 0.18, height: size * 0.10)
            .rotationEffect(.degrees(-30))
            .blur(radius: size * 0.01)
            .position(x: size * 0.34, y: size * 0.21)
    }

    private var fresnel: some View {
        Circle().fill(RadialGradient(stops: [.init(color: ArtRGB.white.opacity(0), location: 0.86),
                                             .init(color: ArtRGB.white.opacity(0.28), location: 0.97),
                                             .init(color: ArtRGB.white.opacity(0.12), location: 1)],
                                     center: .center, startRadius: 0, endRadius: size / 2))
    }
}

#Preview("Dark") {
    HStack(spacing: 24) {
        VitalityOrbArt(size: 96, vitality: 81, glow: Theme.textSecondary, mode: .alive)
        VitalityOrbArt(size: 96, vitality: 40, glow: Theme.textSecondary, mode: .alive)
        VitalityOrbArt(size: 96, vitality: nil, glow: Theme.textTertiary, mode: .dim)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    HStack(spacing: 24) {
        VitalityOrbArt(size: 96, vitality: 62, glow: Theme.textSecondary, mode: .alive)
        VitalityOrbArt(size: 96, vitality: nil, glow: Theme.textSecondary, mode: .calibrating)
    }
    .designPreview(.light)
}
