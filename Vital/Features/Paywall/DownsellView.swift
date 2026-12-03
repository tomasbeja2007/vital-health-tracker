import SwiftUI
import StoreKit

/// "Not ready for a year?" — the once-only offer. Dismissing returns to the main paywall.
struct DownsellView: View {
    let onBack: () -> Void
    @Environment(AppServices.self) private var services
    @State private var isWorking = false
    @State private var message: LocalizedStringKey?

    private var store: EntitlementManager { services.entitlements }
    private var offer: Product? { store.product(ProductID.annualOffer) }
    private var regular: Product? { store.product(ProductID.annual) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                closeButton
                VitalityOrb(value: nil, band: .thriving, state: .alive, size: 41)
                    .padding(.top, 24)
                    .accessibilityHidden(true)
                Text("Not ready for a year?")
                    .font(.vDisplay)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.top, 22)
                    .accessibilityAddTraits(.isHeader)
                intro
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                offerSection
                    .padding(.top, 28)
                footer
            }
            .padding(.horizontal, Theme.margin)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }

    private var closeButton: some View {
        Button(action: onBack) {
            Image(systemName: "xmark")
                .font(.vBody.weight(.medium))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 8)
        .accessibilityLabel(Text("Back to plans"))
    }

    @ViewBuilder
    private var intro: some View {
        if let offer, let regular, let saving = StorePricing.savingsPercent(offer, against: regular.priceAsDouble) {
            Text("Here's a smaller first step, offered once. Everything in \(Brand.name) Pro, for \(saving)% less.")
        } else {
            Text("Here's a smaller first step, offered once. Everything in \(Brand.name) Pro.")
        }
    }

    @ViewBuilder
    private var offerSection: some View {
        if let offer {
            DownsellOfferCard(offer: offer, regular: regular)
        } else if store.productsState == .failed || store.productsState == .loaded {
            PlansUnavailableCard { Task { await store.loadProducts() } }
        } else {
            SkeletonCard(height: 220)
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let offer {
                GlowButton("Get a year for \(offer.displayPrice)") { buy(offer) }
                    .disabled(isWorking)
                    .opacity(isWorking ? 0.5 : 1)
                    .padding(.top, 24)
            }
            Button(action: onBack) {
                Text("Back to plans")
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let message {
                Text(message).font(.vCaption.weight(.medium)).foregroundStyle(Theme.textPrimary)
            }
            if let offer {
                Text("\(offer.displayPrice) per year, charged today. Renews automatically at \(offer.displayPrice) unless cancelled at least 24 hours before the end of the period. Manage in Settings.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
            }
            PaywallLinks(onRestore: restore)
                .padding(.bottom, 12)
        }
    }

    private func buy(_ product: Product) {
        guard !isWorking else { return }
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
        Task {
            await store.restore()
            if !store.isEntitled { message = "No active subscription was found for this Apple Account." }
            isWorking = false
        }
    }
}

#Preview("Downsell") {
    DownsellView(onBack: {})
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .vDeepBackground()
        .environment(\.colorScheme, .dark)
        .previewServices()
}
