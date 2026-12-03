import SwiftUI
import UIKit

/// Explains that read access can't be inspected by apps, and opens Settings.
struct HealthAccessPage: View {
    @Environment(AppServices.self) private var services
    @Environment(\.openURL) private var openURL

    var body: some View {
        SettingsSubpage("Health access") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Apple keeps your choices private")
                    .font(.vHeadline)
                    .foregroundStyle(Theme.textPrimary)
                Text("To protect your privacy, iOS never tells apps which Health types you allowed. \(Brand.name) only sees the data it can read, so if a score or vital stays empty, the switch for it may be off.")
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Check it in Settings → Health → Data Access & Devices → \(Brand.name).")
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .glassCard(radius: Theme.Radius.card)
            GlowButton("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            PillButton("Ask again", systemImage: "heart.text.square") {
                Task { await services.repository.requestAuthorization() }
            }
            .frame(maxWidth: .infinity)
            Text("\(Brand.name) only reads from Apple Health. It never writes to it.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 4)
        }
    }
}

#Preview {
    NavigationStack { HealthAccessPage() }
        .previewServices()
}
