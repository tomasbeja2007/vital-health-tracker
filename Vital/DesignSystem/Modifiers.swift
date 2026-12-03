import SwiftUI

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
