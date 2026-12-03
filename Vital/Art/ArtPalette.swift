import SwiftUI
import VitalCore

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
    static let moon = ArtRGB(0xE9EEF0)
    static let shadeInk = ArtRGB(0x08101A)
}

/// mulberry32 — identical to the Python generator (wrapping UInt32 arithmetic).
nonisolated struct Mulberry32: Sendable {
    private var state: UInt32

    init(seed: UInt32) {
        state = seed
    }

    mutating func next() -> Double {
        state = state &+ 0x6D2B_79F5
        var t = state
        t = (t ^ (t >> 15)) &* (t | 1)
        t ^= t &+ ((t ^ (t >> 7)) &* (t | 61))
        return Double(t ^ (t >> 14)) / 4_294_967_296.0
    }
}

nonisolated struct ScenePalette: Sendable {
    nonisolated struct Stop: Sendable {
        var offset: Double
        var color: ArtRGB
    }

    var sky: [Stop]
    /// Radial glow: centre and radius in unit coordinates, colour, opacity.
    var glowCenter: CGPoint
    var glowRadius: Double
    var glowColor: ArtRGB
    var glowOpacity: Double
    var hasMoon: Bool
    var ridges: [ArtRGB]
    var mist: ArtRGB
    var stars: Int

    private static func rgbs(_ list: [UInt32]) -> [ArtRGB] {
        list.map { hex in ArtRGB(hex) }
    }

    private static func stops(_ list: [(Double, UInt32)]) -> [Stop] {
        list.map { item in Stop(offset: item.0, color: ArtRGB(item.1)) }
    }

    static func palette(for time: TimeOfDay, dark: Bool) -> ScenePalette {
        switch (time, dark) {
        case (.dawn, true):
            ScenePalette(sky: stops([(0, 0x101829), (0.42, 0x2A3354), (0.66, 0x6E6585), (0.84, 0xD9967E)]),
                         glowCenter: CGPoint(x: 0.70, y: 0.62), glowRadius: 0.55, glowColor: ArtRGB(0xFFC2A0), glowOpacity: 0.6,
                         hasMoon: false, ridges: rgbs([0x7C7395, 0x56547A, 0x383B5A, 0x22283D, 0x121824]),
                         mist: ArtRGB(0xC9B7C9), stars: 0)
        case (.day, true):
            ScenePalette(sky: stops([(0, 0x142B42), (0.45, 0x2F5F7C), (0.85, 0x8DB7C4)]),
                         glowCenter: CGPoint(x: 0.36, y: 0.30), glowRadius: 0.6, glowColor: ArtRGB(0xE8F1E6), glowOpacity: 0.28,
                         hasMoon: false, ridges: rgbs([0x5D8697, 0x4A7282, 0x365869, 0x213B46, 0x122128]),
                         mist: ArtRGB(0xB9D3D6), stars: 0)
        case (.dusk, true):
            ScenePalette(sky: stops([(0, 0x12121F), (0.38, 0x30264A), (0.64, 0x7A4766), (0.84, 0xE2825F)]),
                         glowCenter: CGPoint(x: 0.28, y: 0.64), glowRadius: 0.55, glowColor: ArtRGB(0xFFAA80), glowOpacity: 0.55,
                         hasMoon: false, ridges: rgbs([0x835C7E, 0x5B3C5F, 0x3B2945, 0x251B31, 0x14111D]),
                         mist: ArtRGB(0xB98FA6), stars: 6)
        case (.night, true):
            ScenePalette(sky: stops([(0, 0x05070B), (0.5, 0x0A141D), (0.86, 0x123039)]),
                         glowCenter: CGPoint(x: 0.5, y: 0.74), glowRadius: 0.6, glowColor: ArtRGB(0x2E6B5C), glowOpacity: 0.55,
                         hasMoon: true, ridges: rgbs([0x1F343C, 0x172A32, 0x112028, 0x0C171D, 0x080F13]),
                         mist: ArtRGB(0x2E5A5A), stars: 90)
        case (.dawn, false):
            ScenePalette(sky: stops([(0, 0xAEB6D2), (0.45, 0xD3CFE0), (0.7, 0xF1D9CE), (0.86, 0xF7CDB6)]),
                         glowCenter: CGPoint(x: 0.70, y: 0.62), glowRadius: 0.55, glowColor: ArtRGB(0xFFD9C2), glowOpacity: 0.65,
                         hasMoon: false, ridges: rgbs([0xC9C1D6, 0xABA6C3, 0x8D8DAE, 0x6F7493, 0x585E7A]),
                         mist: ArtRGB(0xF4EAF0), stars: 0)
        case (.day, false):
            ScenePalette(sky: stops([(0, 0x86AFC6), (0.5, 0xB7D3DE), (0.86, 0xE5EFEE)]),
                         glowCenter: CGPoint(x: 0.36, y: 0.30), glowRadius: 0.6, glowColor: ArtRGB(0xFFFFFF), glowOpacity: 0.35,
                         hasMoon: false, ridges: rgbs([0xB6CDD3, 0x93B2BC, 0x7096A2, 0x557D8A, 0x426774]),
                         mist: ArtRGB(0xF2F6F4), stars: 0)
        case (.dusk, false):
            ScenePalette(sky: stops([(0, 0x6E6A93), (0.42, 0xA98FB0), (0.68, 0xE0A7A2), (0.86, 0xF4B892)]),
                         glowCenter: CGPoint(x: 0.28, y: 0.64), glowRadius: 0.55, glowColor: ArtRGB(0xFFC7A4), glowOpacity: 0.6,
                         hasMoon: false, ridges: rgbs([0xBB98B0, 0x9A7898, 0x7A5D7E, 0x5F4766, 0x4B3853]),
                         mist: ArtRGB(0xF2DDE2), stars: 3)
        case (.night, false):
            ScenePalette(sky: stops([(0, 0x2C3A52), (0.5, 0x45597A), (0.86, 0x7E9BA8)]),
                         glowCenter: CGPoint(x: 0.5, y: 0.74), glowRadius: 0.6, glowColor: ArtRGB(0x7FC8B4), glowOpacity: 0.45,
                         hasMoon: true, ridges: rgbs([0x6E8496, 0x5A7086, 0x475C73, 0x374A60, 0x2B3B4F]),
                         mist: ArtRGB(0xA9C4C6), stars: 30)
        }
    }
}

/// Orb colours shift from teal (high Vitality) toward peach / rose (low). Dim = desaturated stone grey.
nonisolated struct OrbPalette: Sendable {
    var teal: ArtRGB
    var lavender: ArtRGB
    var peach: ArtRGB

    static let high = OrbPalette(teal: ArtRGB(0x6EF3D6), lavender: ArtRGB(0xB9BAE9), peach: ArtRGB(0xFFC7A8))
    static let mid = OrbPalette(teal: ArtRGB(0xA8DCCB), lavender: ArtRGB(0xE3BBD3), peach: ArtRGB(0xFFB08E))
    static let low = OrbPalette(teal: ArtRGB(0xFFC7A8), lavender: ArtRGB(0xE9B4C8), peach: ArtRGB(0xF6A98C))
    static let dim = OrbPalette(teal: ArtRGB(0x9AA0A3), lavender: ArtRGB(0x8B9094), peach: ArtRGB(0xA7A6A2))

    static func forVitality(_ vitality: Int?) -> OrbPalette {
        guard let vitality else { return high }
        let v = Double(vitality)
        if v >= 70 { return high }
        if v >= 45 { return mid.mixed(with: high, (v - 45) / 25) }
        return low.mixed(with: mid, (v - 20) / 25)
    }

    func mixed(with other: OrbPalette, _ t: Double) -> OrbPalette {
        OrbPalette(teal: teal.mixed(with: other.teal, t), lavender: lavender.mixed(with: other.lavender, t),
                   peach: peach.mixed(with: other.peach, t))
    }
}
