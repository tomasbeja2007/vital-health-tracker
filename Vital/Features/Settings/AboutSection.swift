import SwiftUI
import StoreKit

/// About the numbers, privacy, support, rating and legal links.
struct AboutSection: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        SettingsGroup("About") {
            NavigationLink(value: SettingsPage.aboutNumbers) {
                SettingsRow(icon: "info.circle", title: "About the numbers",
                            subtitle: Text("How each score works. Not a medical device.")) { SettingsChevron() }
            }
            SettingsDivider()
            NavigationLink(value: SettingsPage.privacy) {
                SettingsRow(icon: "lock.shield", title: "Privacy",
                            subtitle: Text("Your health data never leaves this iPhone")) { SettingsChevron() }
            }
            SettingsDivider()
            linkRow(icon: "envelope", title: "Contact support") { openURL(Brand.supportMailURL) }
            SettingsDivider()
            linkRow(icon: "star", title: "Rate \(Brand.name)") { requestReview() }
            SettingsDivider()
            linkRow(icon: "doc.text", title: "Terms of use") { openURL(Brand.termsURL) }
            SettingsDivider()
            linkRow(icon: "hand.raised", title: "Privacy policy") { openURL(Brand.privacyPolicyURL) }
        }
        .buttonStyle(.plain)
    }

    private func linkRow(icon: String, title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            SettingsRow(icon: icon, title: title) { SettingsChevron() }
        }
    }
}
