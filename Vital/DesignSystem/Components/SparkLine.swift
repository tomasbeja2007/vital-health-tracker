import SwiftUI

/// Minimal trend line: 1.6 pt line in the tint, today's dot with a halo, no axes.
struct SparkLine: View {
    let values: [Double]
    let tint: Color
    let highlightLast: Bool
    var height: CGFloat = 34

    init(values: [Double], tint: Color, highlightLast: Bool = true, height: CGFloat = 34) {
        self.values = values
        self.tint = tint
        self.highlightLast = highlightLast
        self.height = height
    }

    var body: some View {
        let values = self.values
        let tint = self.tint
        let highlightLast = self.highlightLast
        Canvas { context, size in
            SparkLineRenderer.draw(&context, size: size, values: values, tint: tint, highlightLast: highlightLast)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

nonisolated enum SparkLineRenderer {
    static func draw(_ context: inout GraphicsContext, size: CGSize, values: [Double], tint: Color, highlightLast: Bool) {
        guard values.count > 1, let low = values.min(), let high = values.max() else { return }
        let pad = 5.0
        let span = high - low == 0 ? 1 : high - low
        let points = values.enumerated().map { index, value in
            CGPoint(x: pad + Double(index) * (size.width - 2 * pad) / Double(values.count - 1),
                    y: size.height - pad - (value - low) / span * (size.height - 2 * pad))
        }
        var path = Path()
        path.addLines(points)
        context.stroke(path, with: .color(tint.opacity(0.9)),
                       style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        guard highlightLast, let last = points.last else { return }
        context.fill(Path(ellipseIn: CGRect(x: last.x - 7, y: last.y - 7, width: 14, height: 14)), with: .color(tint.opacity(0.18)))
        context.fill(Path(ellipseIn: CGRect(x: last.x - 3.4, y: last.y - 3.4, width: 6.8, height: 6.8)), with: .color(tint))
    }
}
