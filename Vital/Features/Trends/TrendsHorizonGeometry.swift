import SwiftUI
import VitalCore

/// Geometry of the Trends horizon: a wide arc of a big circle, designed on a 393 × 340 canvas
/// (circle centre (196.5, 810), radius 560; a score maps to x = 20 + 353 · score / 100) and scaled to width.
struct TrendsHorizonGeometry {
    static let designWidth: CGFloat = 393
    static let designHeight: CGFloat = 340

    let width: CGFloat

    var scale: CGFloat { width / Self.designWidth }
    var height: CGFloat { Self.designHeight * scale }
    var centre: CGPoint { CGPoint(x: width / 2, y: 810 * scale) }
    var radius: CGFloat { 560 * scale }
    var margin: CGFloat { 20 * scale }
    var orbCentreY: CGFloat { 104 * scale }

    /// Height of the arc at x (on the upper half of the circle).
    func y(atX x: CGFloat) -> CGFloat {
        let dx = x - centre.x
        return centre.y - (max(radius * radius - dx * dx, 0)).squareRoot()
    }

    func x(for score: Int) -> CGFloat {
        let clamped = CGFloat(min(max(score, 0), 100))
        return margin + (width - 2 * margin) * clamped / 100
    }

    /// The arc, sampled as a smooth polyline from just beyond both edges.
    func arc() -> Path {
        Path { path in
            let start = -margin
            let end = width + margin
            let steps = 64
            for step in 0...steps {
                let x = start + (end - start) * CGFloat(step) / CGFloat(steps)
                let point = CGPoint(x: x, y: y(atX: x))
                if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
    }

    /// Bubble centres on the arc, nudged apart so two close scores never overlap.
    func positions(for bubbles: [TrendsBubble], minimumGap: CGFloat = 38) -> [MetricKind: CGPoint] {
        let gap = minimumGap * scale
        let sorted = bubbles.sorted { $0.score < $1.score }
        var xs = sorted.map { x(for: $0.score) }
        for index in xs.indices.dropFirst() where xs[index] - xs[index - 1] < gap {
            xs[index] = xs[index - 1] + gap
        }
        if let last = xs.last, last > width - margin {
            let shift = last - (width - margin)
            xs = xs.map { $0 - shift }
        }
        var result: [MetricKind: CGPoint] = [:]
        for (bubble, x) in zip(sorted, xs) {
            result[bubble.kind] = CGPoint(x: x, y: y(atX: x))
        }
        return result
    }
}
