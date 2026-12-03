import SwiftUI

/// Loading placeholder shaped like a card (no spinners anywhere): faint bars with a slow shimmer,
/// static under Reduce Motion / Low Power.
struct SkeletonCard: View {
    let height: CGFloat

    init(height: CGFloat) {
        self.height = height
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
        VStack(alignment: .leading, spacing: 10) {
            bar(width: 0.35, height: 10)
            bar(width: 0.8, height: 16)
            if height > 110 { bar(width: 0.6, height: 12) }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: .topLeading)
        .glassCard()
        .overlay { Shimmer().clipShape(shape) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Loading"))
    }

    private func bar(width fraction: CGFloat, height: CGFloat) -> some View {
        GeometryReader { proxy in
            Capsule(style: .continuous)
                .fill(Theme.stroke)
                .frame(width: proxy.size.width * fraction, height: height)
        }
        .frame(height: height)
    }
}

private struct Shimmer: View {
    var body: some View {
        AmbientClock { seconds in
            GeometryReader { proxy in
                let phase = seconds.truncatingRemainder(dividingBy: 1.6) / 1.6
                let width = proxy.size.width
                LinearGradient(colors: [Theme.textPrimary.opacity(0), Theme.textPrimary.opacity(0.06),
                                        Theme.textPrimary.opacity(0)],
                               startPoint: .leading, endPoint: .trailing)
                    .frame(width: width * 0.5)
                    .offset(x: -width * 0.5 + phase * width * 1.5)
                    .opacity(seconds == 0 ? 0 : 1)
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview("Dark") {
    VStack(spacing: 12) {
        SkeletonCard(height: 132)
        SkeletonCard(height: 88)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    SkeletonCard(height: 116).designPreview(.light)
}
