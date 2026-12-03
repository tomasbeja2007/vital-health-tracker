import SwiftUI
import StoreKit

/// Annual + monthly cards from live StoreKit prices; skeletons while loading, a retry card if they fail.
struct PlanPicker: View {
    @Environment(AppServices.self) private var services
    @Binding var selectedID: String

    var body: some View {
        let store = services.entitlements
        if let annual = store.product(ProductID.annual), let monthly = store.product(ProductID.monthly) {
            cards(annual: annual, monthly: monthly)
        } else if store.productsState == .failed || store.productsState == .loaded {
            PlansUnavailableCard { Task { await store.loadProducts() } }
        } else {
            HStack(spacing: 10) {
                SkeletonCard(height: 92)
                SkeletonCard(height: 92)
            }
        }
    }

    private func cards(annual: Product, monthly: Product) -> some View {
        let trial = services.entitlements.isEligibleForIntroOffer ? annual.introTrialPeriod : nil
        let saving = StorePricing.savingsPercent(annual, against: monthly.priceAsDouble * 12)
        let badge: String? = if let trial {
            String(localized: "\(StorePricing.length(trial)) free")
        } else if let saving {
            String(localized: "Save \(saving)%")
        } else {
            nil
        }
        return HStack(spacing: 10) {
            PlanCard(title: "Annual", price: annual.monthlyEquivalentText,
                     detail: String(localized: "\(annual.displayPrice) billed yearly"),
                     badge: badge, isSelected: selectedID == ProductID.annual) { selectedID = ProductID.annual }
            PlanCard(title: "Monthly", price: monthly.displayPrice,
                     detail: String(localized: "Billed monthly"),
                     badge: nil, isSelected: selectedID == ProductID.monthly) { selectedID = ProductID.monthly }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 10)
        .sensoryFeedback(.selection, trigger: selectedID)
    }
}

/// Shown when StoreKit returns no products: no prices are invented, just a calm retry.
struct PlansUnavailableCard: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Plans couldn't load.")
                .font(.vBody.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
            Text("Check your connection, then try again.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
            PillButton("Try again", systemImage: "arrow.clockwise", action: onRetry)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassCard(radius: Theme.Radius.card)
    }
}
