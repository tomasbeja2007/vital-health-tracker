import SwiftUI

/// Glass values per appearance (mirrors `mockups/shared.css` --glass*). Dark: white-ish 4.5–7.5 % over blur.
/// Light: frosted white 72–80 % + 6 % ink edge + soft shadow (y 6, blur 20).
struct GlassPalette {
    let scheme: ColorScheme
    var isDark: Bool { scheme != .light }

    var fillTop: Color { isDark ? Theme.textPrimary.opacity(0.075) : Theme.surface.opacity(0.80) }
    var fill: Color { isDark ? Theme.textPrimary.opacity(0.045) : Theme.surface.opacity(0.72) }
    var rim: Color { isDark ? Theme.textPrimary.opacity(0.14) : Theme.surface.opacity(0.90) }
    /// Selected capsule inside a glass control.
    var strong: Color { isDark ? Theme.textPrimary.opacity(0.10) : Theme.textPrimary.opacity(0.06) }
    var edge: Color { isDark ? Theme.textPrimary.opacity(0.10) : Theme.textPrimary.opacity(0.06) }
    var shadow: Color { isDark ? Color.clear : Theme.textPrimary.opacity(0.06) }
    /// A near-white in both appearances (knob rings, avatar rim).
    var paper: Color { isDark ? Theme.textPrimary : Theme.surface }
}

/// The glass surface: material + faint fill + 1 px top-edge highlight. Reduce Transparency → solid surfaceRaised.
struct GlassBackground<S: InsettableShape>: View {
    let shape: S
    var dense: Bool = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        if reduceTransparency {
            shape.fill(Theme.surfaceRaised)
                .overlay(shape.strokeBorder(Theme.stroke, lineWidth: 1))
        } else {
            ZStack {
                shape.fill(dense ? Material.regular : Material.ultraThin)
                shape.fill(LinearGradient(colors: [palette.fillTop, palette.fill], startPoint: .top, endPoint: .bottom))
                shape.strokeBorder(
                    LinearGradient(stops: [.init(color: palette.rim, location: 0),
                                           .init(color: palette.rim.opacity(0), location: 0.38)],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 1)
                if !palette.isDark {
                    shape.strokeBorder(palette.edge, lineWidth: 1)
                }
            }
            .shadow(color: palette.shadow, radius: 10, x: 0, y: 6)
        }
    }
}

/// Scale-to-0.97 press feedback with the snappy 0.25 s spring.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.vPress, value: configuration.isPressed)
    }
}

/// Night + teal bloom from the top centre (22 % Dark, 18 % Light).
struct ScreenBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let strength = scheme == .light ? 0.18 : 0.22
        ZStack(alignment: .top) {
            Theme.night
            RadialGradient(colors: [Theme.glowTeal.opacity(strength), Theme.glowTeal.opacity(0)],
                           center: UnitPoint(x: 0.5, y: -0.08), startRadius: 0, endRadius: 440)
                .frame(height: 520)
        }
    }
}

/// Deep night + stronger teal bloom (35 %). Always dark (onboarding, paywall).
struct DeepBackground: View {
    var body: some View {
        ZStack(alignment: .top) {
            Theme.deepNight
            RadialGradient(colors: [Theme.glowTeal.opacity(0.35), Theme.glowTeal.opacity(0)],
                           center: UnitPoint(x: 0.5, y: -0.06), startRadius: 0, endRadius: 460)
                .frame(height: 600)
        }
        .environment(\.colorScheme, .dark)
    }
}

extension View {
    /// Glass surface behind the view (radius 24 by default, continuous corners).
    func glassCard(radius: CGFloat = Theme.Radius.card) -> some View {
        background {
            GlassBackground(shape: RoundedRectangle(cornerRadius: radius, style: .continuous))
        }
    }

    /// Glass capsule behind the view (pills, chips, tab bar).
    func glassCapsule(dense: Bool = false) -> some View {
        background { GlassBackground(shape: Capsule(style: .continuous), dense: dense) }
    }

    /// Press feedback for Buttons / NavigationLinks (scale 0.97, snappy 0.25 s).
    /// Applies a ButtonStyle, so do not also apply `.buttonStyle(.plain)` closer to the button.
    func pressable() -> some View {
        buttonStyle(PressableStyle())
    }

    /// App base: night + teal glow, full bleed.
    func vScreenBackground() -> some View {
        background { ScreenBackground().ignoresSafeArea() }
    }

    /// Onboarding / paywall base: deep night + teal bloom, always dark.
    func vDeepBackground() -> some View {
        background { DeepBackground().ignoresSafeArea() }
    }

    /// Fades content into the base behind the floating tab bar (150 pt, solid for the bottom 40 %).
    func tabBarFade() -> some View {
        overlay(alignment: .bottom) {
            LinearGradient(stops: [.init(color: Theme.night, location: 0),
                                   .init(color: Theme.night, location: 0.4),
                                   .init(color: Theme.night.opacity(0), location: 1)],
                           startPoint: .bottom, endPoint: .top)
                .frame(height: 150)
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Extends the hit area to at least 44 pt tall without changing layout.
    func vHitTarget(vertical: CGFloat = 8) -> some View {
        padding(.vertical, vertical)
            .contentShape(Rectangle())
            .padding(.vertical, -vertical)
    }
}

/// 1 px hairline in the stroke token (between rows).
struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.stroke)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

/// Standard preview chrome for design-system previews.
extension View {
    func designPreview(_ scheme: ColorScheme) -> some View {
        padding(Theme.margin)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .vScreenBackground()
            .environment(\.colorScheme, scheme)
            .preferredColorScheme(scheme)
    }
}
