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
