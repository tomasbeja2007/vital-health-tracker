import SwiftUI

/// Plan: Pro status, renewal date, and Apple's manage-subscriptions sheet.
struct PlanSection: View {
    @Environment(AppServices.self) private var services

    private var subtitle: Text {
        let store = services.entitlements
        guard let date = store.renewalDate else { return Text("Active") }
        let day = date.formatted(date: .abbreviated, time: .omitted)
        return store.willAutoRenew ? Text("Renews \(day)") : Text("Ends \(day)")
    }

    var body: some View {
        SettingsGroup("Plan") {
            Button {
                Task { await services.entitlements.showManageSubscriptions() }
            } label: {
                SettingsRow(icon: "sparkles", title: "\(Brand.name) Pro", subtitle: subtitle,
                            badge: services.entitlements.activePlanName, iconTint: Theme.calm) {
                    SettingsChevron(value: String(localized: "Manage"))
                }
            }
            .buttonStyle(.plain)
        }
    }
}
