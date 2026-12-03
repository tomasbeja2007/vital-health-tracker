import SwiftUI
import VitalCore

/// Seeded geometry of one scene in the generator's 393 × 392 design space
/// (port of `scene_svg` in `scripts/gen_art.py`: same PRNG order, same noise, same ridge maths).
nonisolated struct SceneGeometry: Sendable {
    nonisolated struct Star: Sendable {
        var center: CGPoint
        var radius: Double
        var opacity: Double
    }

    static let width: Double = 393
    static let height: Double = 392

    var stars: [Star] = []
    /// Ridge outlines far → near, each from x = 0 to x = width.
    var ridges: [[CGPoint]] = []
    /// Centre line of the valley mist band (in front of ridge 2).
    var mistY: Double = 0

    init(timeOfDay: TimeOfDay, starCount: Int, ridgeCount: Int) {
        let w = Self.width
        let h = Self.height
        var rng = Mulberry32(seed: UInt32(7 * 101 + timeOfDay.rawValue.count))
        for _ in 0..<starCount {
            let x = rng.next() * w
            let y = rng.next() * h * 0.52
            let r = 0.35 + pow(rng.next(), 3) * 1.0
            let opacity = 0.25 + rng.next() * 0.6
            // keep the status bar and the greeting clean (random numbers are still consumed)
            if y < h * 0.15 || (x < w * 0.68 && h * 0.28 < y && y < h * 0.42) { continue }
            stars.append(Star(center: CGPoint(x: x, y: y), radius: r, opacity: opacity))
        }
        for i in 0..<ridgeCount {
            let index = Double(i)
            let baseY = h * (0.54 + 0.075 * index)
            let amp = h * (0.16 + 0.03 * index)
            // Same PRNG order as the generator: coarse → fine.
            let n1 = Self.valueNoise(&rng, 2 + i)
            let n2 = Self.valueNoise(&rng, 7 + 2 * i)
            let n3 = Self.valueNoise(&rng, 22 + 3 * i)
            let n4 = Self.valueNoise(&rng, 60)
            let octaves: [([Double], Double)] = [(n1, amp), (n2, amp * 0.38), (n3, amp * 0.10), (n4, amp * 0.03)]
            var points: [CGPoint] = []
            let steps = 96
            for k in 0...steps {
                let x = w * Double(k) / Double(steps)
                let r0 = Self.ridgeY(x, width: w, octaves: octaves)
                let skewed = min(w, max(0, x + 0.18 * abs(r0)))
                let r = Self.ridgeY(skewed, width: w, octaves: octaves)
                points.append(CGPoint(x: x, y: baseY - amp * 0.62 + abs(r) * 1.35))
            }
            ridges.append(points)
            if i == 2 { mistY = baseY + amp * 0.05 }
        }
    }

    private static func valueNoise(_ rng: inout Mulberry32, _ n: Int) -> [Double] {
        (0..<(n + 2)).map { _ in rng.next() }
    }

    /// Sum of octaves of cosine-interpolated value noise.
    private static func ridgeY(_ x: Double, width: Double, octaves: [([Double], Double)]) -> Double {
        var y = 0.0
        for (values, amp) in octaves {
            let segments = values.count - 2
            let f = x / width * Double(segments)
            let i = min(Int(f), values.count - 2)
            let t = f - Double(i)
            let t2 = (1 - cos(t * .pi)) / 2
            y += (values[i] * (1 - t2) + values[i + 1] * t2 - 0.5) * amp
        }
        return y
    }
}
