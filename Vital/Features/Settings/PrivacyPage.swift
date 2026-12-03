import SwiftUI

/// "Your health data never leaves this iPhone", in four plain points.
struct PrivacyPage: View {
    var body: some View {
        SettingsSubpage("Privacy") {
            Text("Your health data never leaves this iPhone.")
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
            VStack(alignment: .leading, spacing: 0) {
                point("eye", "Read-only", "\(Brand.name) reads from Apple Health and never writes to it.")
                SettingsDivider()
                point("iphone", "On this iPhone", "Every score is calculated here. No accounts, no servers, no analytics.")
                SettingsDivider()
                point("square.grid.2x2", "Widgets", "Widgets read a small summary saved on this iPhone, never Health itself.")
                SettingsDivider()
                point("trash", "Yours to remove", "Delete the app and everything it stored goes with it.")
            }
            .padding(.horizontal, 16)
            .glassCard(radius: Theme.Radius.card)
        }
    }

    private func point(_ icon: String, _ title: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        SettingsRow(icon: icon, title: title, subtitle: Text(text)) { EmptyView() }
            .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { PrivacyPage() }
        .previewServices()
}
