import SwiftUI

/// Literal art colours, ported 1:1 from `scripts/gen_art.py`. Art palettes are illustration data
/// (like the SVGs they reproduce), so they are the one place with literal colours; UI uses Theme tokens.
nonisolated struct ArtRGB: Sendable, Hashable {
    var r: Double
    var g: Double
    var b: Double

    init(_ hex: UInt32) {
        r = Double((hex >> 16) & 0xFF) / 255
        g = Double((hex >> 8) & 0xFF) / 255
        b = Double(hex & 0xFF) / 255
    }

    init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }

    var color: Color { Color(red: r, green: g, blue: b) }

    func opacity(_ value: Double) -> Color { Color(red: r, green: g, blue: b, opacity: value) }

    func mixed(with other: ArtRGB, _ t: Double) -> ArtRGB {
        let k = min(1, max(0, t))
        return ArtRGB(r: r + (other.r - r) * k, g: g + (other.g - g) * k, b: b + (other.b - b) * k)
    }

    static let white = ArtRGB(0xFFFFFF)
    static let shadeInk = ArtRGB(0x0B0C0D)
}

/// Orb tones: shades of grey only. High Vitality = bright pearl silver; low = deeper graphite.
/// Dim (no data) = flat stone grey, further desaturated and darkened by the art view.
nonisolated struct OrbPalette: Sendable {
    /// Lightest tone in the swirl.
    var highlight: ArtRGB
    /// Base of the sphere and the swirl's middle tone.
    var base: ArtRGB
    /// Mid-light sheen that sweeps through the swirl.
    var sheen: ArtRGB

    static let high = OrbPalette(highlight: ArtRGB(0xF1F2F3), base: ArtRGB(0xB6BABE), sheen: ArtRGB(0xD9DBDD))
    static let mid = OrbPalette(highlight: ArtRGB(0xCDCFD1), base: ArtRGB(0x969A9E), sheen: ArtRGB(0xB3B6B9))
    static let low = OrbPalette(highlight: ArtRGB(0xA4A7AA), base: ArtRGB(0x6C7074), sheen: ArtRGB(0x878A8D))
    static let dim = OrbPalette(highlight: ArtRGB(0x8E9194), base: ArtRGB(0x75797C), sheen: ArtRGB(0x828588))

    static func forVitality(_ vitality: Int?) -> OrbPalette {
        guard let vitality else { return high }
        let v = Double(vitality)
        if v >= 70 { return high }
        if v >= 45 { return mid.mixed(with: high, (v - 45) / 25) }
        return low.mixed(with: mid, (v - 20) / 25)
    }

    func mixed(with other: OrbPalette, _ t: Double) -> OrbPalette {
        OrbPalette(highlight: highlight.mixed(with: other.highlight, t), base: base.mixed(with: other.base, t),
                   sheen: sheen.mixed(with: other.sheen, t))
    }
}
