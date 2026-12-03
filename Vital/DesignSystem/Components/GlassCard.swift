import SwiftUI

/// Glass container: radius 24, glass fill, 1 px top highlight. Reduce Transparency → solid surfaceRaised.
struct GlassCard<Content: View>: View {
    let padding: CGFloat
    let radius: CGFloat
    private let content: Content

    init(padding: CGFloat = 16, radius: CGFloat = Theme.Radius.card, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.radius = radius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: radius)
    }
}

#Preview("Dark") {
    GlassCard {
        VStack(alignment: .leading, spacing: 8) {
            Text("Plenty in the tank today.").font(.vHeadline).foregroundStyle(Theme.textPrimary)
            Text("Your HRV is 8 ms above your 30-day median.").font(.vBody).foregroundStyle(Theme.textSecondary)
        }
    }
    .designPreview(.dark)
}

#Preview("Light") {
    GlassCard(radius: Theme.Radius.tile) {
        Text("Health monitor").vLabelStyle().foregroundStyle(Theme.textSecondary)
    }
    .designPreview(.light)
}
