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
            let octaves: [([Double], Double)] = [
                (Self.valueNoise(&rng, 2 + i), amp),
                (Self.valueNoise(&rng, 7 + 2 * i), amp * 0.38),
                (Self.valueNoise(&rng, 22 + 3 * i), amp * 0.10),
                (Self.valueNoise(&rng, 60), amp * 0.03)
            ]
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

/// Draws a scene into a Canvas. Pure function of its inputs; safe from any isolation.
nonisolated enum SceneRenderer {
    /// Maps the 393 × 392 design space onto `size` like SVG `xMidYMid slice`.
    static func fit(_ context: inout GraphicsContext, size: CGSize) {
        let scale = max(size.width / SceneGeometry.width, size.height / SceneGeometry.height)
        context.translateBy(x: (size.width - SceneGeometry.width * scale) / 2,
                            y: (size.height - SceneGeometry.height * scale) / 2)
        context.scaleBy(x: scale, y: scale)
    }

    static func draw(_ context: inout GraphicsContext, size: CGSize, palette: ScenePalette, geometry: SceneGeometry) {
        fit(&context, size: size)
        let w = SceneGeometry.width
        let h = SceneGeometry.height
        let full = Path(CGRect(x: 0, y: 0, width: w, height: h))
        let sky = Gradient(stops: palette.sky.map { Gradient.Stop(color: $0.color.color, location: $0.offset) })
        context.fill(full, with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))

        for star in geometry.stars {
            let rect = CGRect(x: star.center.x - star.radius, y: star.center.y - star.radius,
                              width: star.radius * 2, height: star.radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(ArtRGB.white.opacity(star.opacity)))
        }
        if palette.hasMoon { drawMoon(&context, full: full) }

        let glowCenter = CGPoint(x: palette.glowCenter.x * w, y: palette.glowCenter.y * h)
        let glow = Gradient(colors: [palette.glowColor.opacity(palette.glowOpacity), palette.glowColor.opacity(0)])
        context.fill(full, with: .radialGradient(glow, center: glowCenter, startRadius: 0, endRadius: palette.glowRadius * w))

        for (i, points) in geometry.ridges.enumerated() where i < palette.ridges.count {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: h))
            for point in points { path.addLine(to: point) }
            path.addLine(to: CGPoint(x: w, y: h))
            path.closeSubpath()
            context.fill(path, with: .color(palette.ridges[i].color))
            if i == 2 { drawMistBand(&context, y: geometry.mistY, color: palette.mist) }
        }
    }

    private static func drawMoon(_ context: inout GraphicsContext, full: Path) {
        let center = CGPoint(x: 0.88 * SceneGeometry.width, y: 0.37 * SceneGeometry.height)
        let radius = 8.0
        var halo = context
        halo.addFilter(.blur(radius: 6))
        halo.fill(Path(ellipseIn: CGRect(x: center.x - radius * 3, y: center.y - radius * 3, width: radius * 6, height: radius * 6)),
                  with: .color(ArtRGB.moon.opacity(0.06)))
        var crescent = context
        var mask = full
        let biteRadius = radius * 0.95
        let bite = CGPoint(x: center.x + radius * 0.42, y: center.y - radius * 0.25)
        mask.addEllipse(in: CGRect(x: bite.x - biteRadius, y: bite.y - biteRadius, width: biteRadius * 2, height: biteRadius * 2))
        crescent.clip(to: mask, style: FillStyle(eoFill: true))
        crescent.fill(Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                      with: .color(ArtRGB.moon.opacity(0.9)))
    }

    private static func drawMistBand(_ context: inout GraphicsContext, y: Double, color: ArtRGB) {
        var mist = context
        mist.addFilter(.blur(radius: 6))
        let rect = CGRect(x: -40, y: y - 28, width: SceneGeometry.width + 80, height: 56)
        let gradient = Gradient(stops: [.init(color: color.opacity(0), location: 0),
                                        .init(color: color.opacity(0.32), location: 0.5),
                                        .init(color: color.opacity(0), location: 1)])
        mist.fill(Path(rect), with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: rect.minY),
                                                    endPoint: CGPoint(x: 0, y: rect.maxY)))
    }

    /// Two soft mist blobs across the valley (the mock-up's drifting `.mist` layer). `drift` in points.
    static func drawMistBlobs(_ context: inout GraphicsContext, size: CGSize, color: ArtRGB, drift: Double) {
        fit(&context, size: size)
        context.translateBy(x: drift, y: 0)
        context.addFilter(.blur(radius: 14))
        let w = SceneGeometry.width
        let top = SceneGeometry.height * 0.54
        let boxX = -0.3 * w
        let boxW = 1.6 * w
        let boxH = 70.0
        let blobs: [(cx: Double, rx: Double, opacity: Double)] = [(0.30, 0.5, 0.6), (0.75, 0.4, 0.45)]
        for blob in blobs {
            let center = CGPoint(x: boxX + blob.cx * boxW, y: top + boxH / 2)
            let rx = blob.rx * boxW
            let ry = boxH / 2
            let gradient = Gradient(colors: [color.opacity(blob.opacity * 0.35), color.opacity(0)])
            var blobContext = context
            blobContext.translateBy(x: center.x, y: center.y)
            blobContext.scaleBy(x: rx / ry, y: 1)
            blobContext.fill(Path(ellipseIn: CGRect(x: -ry, y: -ry, width: ry * 2, height: ry * 2)),
                             with: .radialGradient(gradient, center: .zero, startRadius: 0, endRadius: ry))
        }
    }
}
