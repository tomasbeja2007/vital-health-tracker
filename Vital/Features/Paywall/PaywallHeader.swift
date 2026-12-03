import SwiftUI

/// ✕ (until the downsell has been seen), a small orb and the serif promise.
struct PaywallHeader: View {
    let showsClose: Bool
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                VitalityOrb(value: nil, band: .thriving, state: .alive, size: 46)
                    .accessibilityHidden(true)
                if showsClose {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.vBody.weight(.medium))
                            .foregroundStyle(Theme.textTertiary)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(Text("Close"))
                }
            }
            .frame(minHeight: 46)
            Text("Your health,\nfinally in focus.")
                .font(.vSerif(27))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 8)
    }
}
