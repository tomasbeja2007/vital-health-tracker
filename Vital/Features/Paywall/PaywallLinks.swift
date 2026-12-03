import SwiftUI

/// Restore Purchases · Terms · Privacy.
struct PaywallLinks: View {
    let onRestore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: 20) {
            link("Restore purchases", action: onRestore)
            link("Terms") { openURL(Brand.termsURL) }
            link("Privacy") { openURL(Brand.privacyPolicyURL) }
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.vCaption.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
