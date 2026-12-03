import SwiftUI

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
