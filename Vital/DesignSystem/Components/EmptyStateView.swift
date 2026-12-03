import SwiftUI

/// Never a bare "No data": dim orb, a serif line, one sentence, a primary and optional secondary action.
struct EmptyStateView: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let primaryTitle: LocalizedStringKey
    let primary: () -> Void
    let secondaryTitle: LocalizedStringKey?
    let secondary: (() -> Void)?

    init(title: LocalizedStringKey, message: LocalizedStringKey, primaryTitle: LocalizedStringKey,
         primary: @escaping () -> Void, secondaryTitle: LocalizedStringKey? = nil, secondary: (() -> Void)? = nil) {
        self.title = title
        self.message = message
        self.primaryTitle = primaryTitle
        self.primary = primary
        self.secondaryTitle = secondaryTitle
        self.secondary = secondary
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                VitalityOrb(value: nil, band: nil, state: .dim, size: 44)
                Text(title)
                    .font(.vHeadline)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(message)
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                GlowButton(primaryTitle, action: primary)
                    .padding(.top, 4)
                if let secondaryTitle, let secondary {
                    PillButton(secondaryTitle, action: secondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

#Preview("Dark") {
    EmptyStateView(title: "No sleep found for last night.",
                   message: "If you wore your watch to bed, it can take a few minutes to sync.",
                   primaryTitle: "Check again", primary: {},
                   secondaryTitle: "Explore with sample data", secondary: {})
        .designPreview(.dark)
}

#Preview("Light") {
    EmptyStateView(title: "Nothing here yet.", message: "Your first week of trends appears after seven days.",
                   primaryTitle: "Back to Today", primary: {})
        .designPreview(.light)
}
