import SwiftUI
import VitalCore

/// Primary call to action: 56 pt capsule, deep fill, 1.5 pt teal/olive gradient edge, soft inner glow.
/// Always rendered with the dark token values (it lives on onboarding, paywall and empty states).
struct GlowButton: View {
    let title: LocalizedStringKey
    let action: () -> Void

    init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            GlowButtonLabel(title: title)
        }
        .pressable()
    }
}

/// The shared look of `GlowButton` and `HoldToConfirmButton`. `fill` is 0…1 (hold progress).
struct GlowButtonLabel: View {
    let title: LocalizedStringKey
    var fill: Double = 0
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let shape = Capsule(style: .continuous)
        Text(title)
            .font(.callout.weight(.semibold))
            .foregroundStyle(Theme.textPrimary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background {
                ZStack(alignment: .leading) {
                    shape.fill(LinearGradient(colors: [Theme.surface, Theme.deepNight], startPoint: .top, endPoint: .bottom))
                    innerGlow(shape)
                    if fill > 0 { holdFill(shape) }
                    shape.strokeBorder(Self.edge, lineWidth: 1.5)
                }
                .shadow(color: Theme.calm.opacity(0.22), radius: 11)
            }
            .contentShape(shape)
            .opacity(isEnabled ? 1 : 0.45)
            .environment(\.colorScheme, .dark)
    }

    private static var edge: LinearGradient {
        LinearGradient(stops: [.init(color: Theme.balanced.opacity(0.7), location: 0),
                               .init(color: Theme.glowTeal, location: 0.3),
                               .init(color: Theme.glowTeal.opacity(0.25), location: 0.5),
                               .init(color: Theme.glowTeal, location: 0.7),
                               .init(color: Theme.tint(.respiratoryRate).opacity(0.5), location: 1)],
                       startPoint: .leading, endPoint: .trailing)
    }

    private func innerGlow(_ shape: Capsule) -> some View {
        shape.fill(LinearGradient(stops: [.init(color: Theme.balanced.opacity(0.22), location: 0),
                                          .init(color: Theme.balanced.opacity(0), location: 0.22),
                                          .init(color: Theme.calm.opacity(0), location: 0.78),
                                          .init(color: Theme.calm.opacity(0.18), location: 1)],
                                  startPoint: .leading, endPoint: .trailing))
            .blur(radius: 6)
            .clipShape(shape)
    }

    private func holdFill(_ shape: Capsule) -> some View {
        GeometryReader { proxy in
            Capsule(style: .continuous)
                .fill(LinearGradient(colors: [Theme.thriving.opacity(0), Theme.thriving.opacity(0.42)],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(width: max(proxy.size.height, proxy.size.width * fill))
        }
        .padding(1.5)
        .clipShape(shape)
    }
}

#Preview("Dark") {
    VStack(spacing: 16) {
        GlowButton("Continue") {}
        GlowButton("Open Settings") {}.disabled(true)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    GlowButton("Explore with sample data") {}
        .designPreview(.light)
}
