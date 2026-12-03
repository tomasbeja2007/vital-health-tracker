import SwiftUI

/// Profile & Settings sheet in grouped glass, with its own navigation stack for subpages.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    SettingsHeader(onClose: { dismiss() })
                    PlanSection()
                    ProfileSection()
                    DataSection()
                    AppearanceSection()
                    CheckInsSection()
                    AboutSection()
                    #if DEBUG
                    DeveloperSection(onDismiss: { dismiss() })
                    #endif
                    VersionFooter()
                }
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .vScreenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: SettingsPage.self) { page in
                SettingsDestination(page: page)
            }
        }
        .presentationDragIndicator(.visible)
    }
}

private struct VersionFooter: View {
    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        Text("\(Brand.name) \(version)")
            .font(.vCaption)
            .foregroundStyle(Theme.textTertiary)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}

#Preview("Dark") {
    SettingsView()
        .previewServices()
}

#Preview("Light") {
    SettingsView()
        .previewServices(scheme: .light)
}
