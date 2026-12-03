import SwiftUI

/// The first screen: the orb materialises from dim stone-grey into its glowing self over 1.6 s.
struct WelcomeStep: View {
    let model: OnboardingModel
    @State private var materialised = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Brand.name)
                .font(.vSerif(17))
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 24)
            orb
                .frame(maxWidth: .infinity)
            Spacer(minLength: 32)
            ConversationStack(lines: model.visibleLines)
                .padding(.horizontal, 24)
            Button(action: model.continueWelcome) {
                HStack(spacing: 8) {
                    Text("Tap to continue")
                    Image(systemName: "chevron.right")
                        .fontWeight(.medium)
                }
                .font(.vBody.weight(.medium))
                .foregroundStyle(Theme.calm)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 48)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: model.continueWelcome)
        .onAppear(perform: materialise)
    }

    private var orb: some View {
        ZStack {
            Ellipse()
                .fill(RadialGradient(colors: [Theme.glowTeal.opacity(0.28), Theme.glowTeal.opacity(0)],
                                     center: .center, startRadius: 0, endRadius: 140))
                .frame(width: 300, height: 110)
                .offset(y: 80)
            VitalityOrb(value: nil, band: .thriving, state: .dim, size: 130)
                .opacity(materialised ? 0 : 1)
            VitalityOrb(value: nil, band: .thriving, state: .alive, size: 130)
                .opacity(materialised ? 1 : 0)
                .scaleEffect(materialised ? 1 : 0.92)
        }
        .accessibilityHidden(true)
    }

    private func materialise() {
        guard !materialised else { return }
        if reduceMotion {
            materialised = true
        } else {
            withAnimation(.easeOut(duration: 1.6)) { materialised = true }
        }
    }
}

#Preview("Welcome") {
    WelcomeStep(model: OnboardingModel())
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .vDeepBackground()
        .previewServices()
}
