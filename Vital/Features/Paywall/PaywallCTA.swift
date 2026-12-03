import SwiftUI
import StoreKit

/// The call to action, "No payment due now" and the auto-renew small print, left-aligned under the button.
struct PaywallCTA: View {
    let product: Product?
    let trial: Product.SubscriptionPeriod?
    let isWorking: Bool
    let message: LocalizedStringKey?
    let onBuy: () -> Void

    private var title: LocalizedStringKey {
        guard let trial else { return "Continue" }
        return StorePricing.isOneWeek(trial) ? "Start my free week" : "Start my free trial"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GlowButton(title, action: onBuy)
                .disabled(product == nil || isWorking)
                .opacity(product == nil || isWorking ? 0.5 : 1)
            if trial != nil {
                Label {
                    Text("No payment due now")
                } icon: {
                    Image(systemName: "checkmark")
                        .fontWeight(.medium)
                        .foregroundStyle(Theme.calm)
                }
                .font(.vCaption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 8)
            }
            if let product {
                PaywallCopy.smallPrint(for: product, trial: trial)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
            }
            if let message {
                Text(message)
                    .font(.vCaption.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum PaywallCopy {
    /// Price, period, trial length and auto-renew terms, in one sentence set per case.
    static func smallPrint(for product: Product, trial: Product.SubscriptionPeriod?) -> Text {
        let price = product.displayPrice
        let isMonthly = product.id == ProductID.monthly
        if let trial {
            let length = StorePricing.length(trial)
            return isMonthly
                ? Text("\(length) free, then \(price) per month. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage in Settings.")
                : Text("\(length) free, then \(price) per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage in Settings.")
        }
        return isMonthly
            ? Text("\(price) per month. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage in Settings.")
            : Text("\(price) per year. Renews automatically unless cancelled at least 24 hours before the end of the period. Manage in Settings.")
    }
}
