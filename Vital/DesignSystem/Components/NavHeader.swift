import SwiftUI

/// Custom detail navigation: glass back circle, centred title + optional subtitle (date). 52 pt tall.
struct NavHeader: View {
    let title: LocalizedStringKey
    let subtitle: String?
    let onBack: () -> Void

    init(title: LocalizedStringKey, subtitle: String?, onBack: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
    }

    var body: some View {
        HStack(spacing: 4) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 40, height: 40)
                    .background { GlassBackground(shape: Circle()) }
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .pressable()
            .accessibilityLabel(Text("Back"))

            VStack(spacing: 2) {
                Text(title)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                if let subtitle {
                    Text(verbatim: subtitle)
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Color.clear.frame(width: 44, height: 44)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 52)
    }
}

#Preview("Dark") {
    NavHeader(title: "Recovery", subtitle: "Tue, Mar 10") {}
        .designPreview(.dark)
}

#Preview("Light") {
    NavHeader(title: "Heart rate variability", subtitle: nil) {}
        .designPreview(.light)
}
