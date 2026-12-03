import SwiftUI

/// Summary: three rows with icons.
struct SummaryBody: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            row("circle.circle", "Three daily scores, tuned to your baseline")
            row("waveform.path.ecg", "Every vital, in one calm place")
            row("moon.stars", "Gentle bedtime and morning check-ins")
        }
    }

    private func row(_ icon: String, _ text: LocalizedStringKey) -> some View {
        HStack(spacing: 14) {
            IconChip(systemName: icon, tint: Theme.calm, size: 36)
            Text(text)
                .font(.vBody.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Notifications primer: what a check-in looks like before the real prompt appears.
struct NotificationsPreviewBody: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("A note when your morning scores are ready, and one before your suggested bedtime. Nothing else.")
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 12) {
                IconChip(systemName: "sun.max", tint: Theme.calm, size: 36)
                VStack(alignment: .leading, spacing: 4) {
                    Text(Brand.name)
                        .vLabelStyle()
                        .foregroundStyle(Theme.textSecondary)
                    Text("Your Recovery is \(72)%. Thriving day ahead.")
                        .font(.vBody)
                        .foregroundStyle(Theme.textPrimary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .glassCard(radius: Theme.Radius.card)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("Example check-in: Your Recovery is \(72)%. Thriving day ahead."))
        }
    }
}

/// The last screen before the hold: the orb, alive.
struct BeginBody: View {
    var body: some View {
        VStack(spacing: 16) {
            VitalityOrb(value: nil, band: .thriving, state: .alive, size: 110)
                .padding(.top, 24)
                .accessibilityHidden(true)
            Text("Hold the button below to step in.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview("Summary") {
    SummaryBody().padding(24).vDeepBackground().previewServices()
}
