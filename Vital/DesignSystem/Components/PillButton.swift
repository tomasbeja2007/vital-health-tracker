import SwiftUI

/// Secondary action: glass capsule, 44 pt minimum height, 15 pt medium label, optional trailing symbol.
struct PillButton: View {
    let title: LocalizedStringKey
    let systemImage: String?
    let action: () -> Void

    init(_ title: LocalizedStringKey, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 12, weight: .medium))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(Theme.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .glassCapsule()
            .contentShape(Capsule(style: .continuous))
        }
        .pressable()
    }
}

#Preview("Dark") {
    VStack(spacing: 12) {
        PillButton("Why 78%?", systemImage: "chevron.right") {}
        PillButton("Restore purchases") {}
    }
    .designPreview(.dark)
}

#Preview("Light") {
    PillButton("Why 78%?", systemImage: "chevron.right") {}
        .designPreview(.light)
}
