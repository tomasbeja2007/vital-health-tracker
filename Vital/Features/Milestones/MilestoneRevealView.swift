import SwiftUI
import VitalCore

/// Full-screen reveal of one milestone stone, with the date it was found. Always dark.
struct MilestoneRevealView: View {
    let kind: MilestoneKind
    let unlockedOn: Date
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    init(kind: MilestoneKind, unlockedOn: Date) {
        self.kind = kind
        self.unlockedOn = unlockedOn
    }

    var body: some View {
        VStack(spacing: 0) {
            closeButton
            Spacer(minLength: 8)
            stone
            copy
                .padding(.top, 24)
            Text("Found \(unlockedOn.formatted(date: .abbreviated, time: .omitted))")
                .font(.vCaption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 14)
                .frame(minHeight: 32)
                .glassCard(radius: 16)
                .padding(.top, 24)
            Spacer(minLength: 24)
            GlowButton("Add to my shelf") { dismiss() }
                .padding(.bottom, 12)
        }
        .padding(.horizontal, Theme.margin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .vDeepBackground()
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear(perform: reveal)
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "xmark")
                .font(.vCaption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 36, height: 36)
                .glassCard(radius: 18)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.top, 8)
        .accessibilityLabel(Text("Close"))
    }

    private var stone: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Theme.calm.opacity(0.24), Theme.calm.opacity(0.06), Theme.calm.opacity(0)],
                                     center: .center, startRadius: 0, endRadius: 180))
                .frame(width: 360, height: 360)
            MilestoneStone(kind: kind, unlocked: true, size: 224)
                .shadow(color: Theme.glowTeal.opacity(0.3), radius: 24, y: 16)
                .scaleEffect(appeared ? 1 : 0.86)
                .opacity(appeared ? 1 : 0)
        }
        .frame(height: 280)
        .accessibilityHidden(true)
    }

    private var copy: some View {
        VStack(spacing: 12) {
            Text("Milestone found")
                .vLabelStyle()
                .foregroundStyle(Theme.calm)
            Text(MilestoneCopy.revealTitle(kind))
                .font(.vDisplay)
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(MilestoneCopy.detail(kind))
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func reveal() {
        guard !appeared else { return }
        if reduceMotion {
            appeared = true
        } else {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.82)) { appeared = true }
        }
    }
}

#Preview("Seven bedtimes") {
    MilestoneRevealView(kind: .sevenBedtimes, unlockedOn: .now)
        .previewServices()
}
