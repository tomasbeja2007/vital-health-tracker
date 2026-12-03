import SwiftUI
import StoreKit

/// Mandatory paywall. The first tap on ✕ shows the one-time downsell; there is no way past without an entitlement.
struct PaywallView: View {
    @Environment(AppServices.self) private var services
    @State private var selectedID = ProductID.annual
    @State private var showsDownsell = false
    @State private var isWorking = false
    @State private var message: LocalizedStringKey?

    private var store: EntitlementManager { services.entitlements }
    private var selected: Product? { store.product(selectedID) }
    private var trial: Product.SubscriptionPeriod? {
        guard store.isEligibleForIntroOffer else { return nil }
        return selected?.introTrialPeriod
    }

    var body: some View {
        ZStack {
            if showsDownsell {
                DownsellView(onBack: { showsDownsell = false })
                    .transition(.opacity)
            } else {
                plans
                    .transition(.opacity)
            }
        }
        .animation(.vSheet, value: showsDownsell)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .vDeepBackground()
        .environment(\.colorScheme, .dark)
        .task {
            if store.products.isEmpty { await store.loadProducts() }
        }
    }

    private var plans: some View {
        ScrollView {
            VStack(spacing: 0) {
                PaywallHeader(showsClose: !services.settings.hasSeenDownsell, onClose: openDownsell)
                TrialTimeline(showsTrial: trial.map(StorePricing.isOneWeek) ?? false)
                    .padding(.top, 28)
                PlanPicker(selectedID: $selectedID)
                    .padding(.top, 24)
                PaywallCTA(product: selected, trial: trial, isWorking: isWorking, message: message, onBuy: buy)
                    .padding(.top, 20)
                PaywallLinks(onRestore: restore)
                    .padding(.top, 20)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, Theme.margin)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }

    private func openDownsell() {
        services.settings.hasSeenDownsell = true
        showsDownsell = true
    }

    private func buy() {
        guard let product = selected, !isWorking else { return }
        isWorking = true
        message = nil
        Task {
            do {
                let entitled = try await store.purchase(product)
                if !entitled && store.lastPurchaseWasPending {
                    message = "Your purchase is waiting for approval. You'll get in as soon as it's confirmed."
                }
            } catch {
                message = "The purchase didn't go through. Please try again."
            }
            isWorking = false
        }
    }

    private func restore() {
        guard !isWorking else { return }
        isWorking = true
        message = nil
        Task {
            await store.restore()
            if !store.isEntitled {
                message = "No active subscription was found for this Apple Account."
            }
            isWorking = false
        }
    }
}

#Preview("Paywall") {
    PaywallView()
        .previewServices()
}
