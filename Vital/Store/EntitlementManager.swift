import Foundation
import Observation
import StoreKit
import UIKit

/// Owns everything StoreKit: the live transaction listener, current entitlements, products and purchases.
/// `.unverified` transactions never grant access; revoked, expired or refunded ones drop back to the paywall.
@Observable
final class EntitlementManager {
    enum ProductsState: Equatable { case idle, loading, loaded, failed }

    var isEntitled = false
    var products: [Product] = []
    var renewalDate: Date?
    var activePlanName: String?
    var willAutoRenew = true
    var productsState: ProductsState = .idle
    var isEligibleForIntroOffer = true
    var lastPurchaseWasPending = false
    /// False until the first `currentEntitlements` pass finishes (RootView holds the paywall until then).
    var hasResolvedEntitlements = false

    @ObservationIgnored private var updatesTask: Task<Void, Never>?
    @ObservationIgnored private var debugEntitled = false

    init() {}

    /// Called once at launch, before any UI.
    func start() {
        guard updatesTask == nil else { return }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-VitalSkipPaywall") {
            grantDebugEntitlement()
        }
        #endif
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                guard let self else { return }
                await self.process(update)
            }
        }
        Task { await refreshEntitlements() }
    }

    func product(_ id: String) -> Product? {
        products.first { $0.id == id }
    }

    func loadProducts() async {
        guard productsState != .loading else { return }
        productsState = .loading
        do {
            let loaded = try await Product.products(for: ProductID.all)
            products = ProductID.all.compactMap { id in loaded.first { $0.id == id } }
            productsState = products.isEmpty ? .failed : .loaded
            if let annual = product(ProductID.annual) {
                let eligible = await annual.subscription?.isEligibleForIntroOffer
                isEligibleForIntroOffer = eligible ?? false
            }
        } catch {
            productsState = .failed
        }
    }

    /// True when the purchase left the user entitled. Pending (Ask to Buy) and cancelled return false.
    func purchase(_ product: Product) async throws -> Bool {
        lastPurchaseWasPending = false
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            guard case .verified(let transaction) = verification else { return false }
            await transaction.finish()
            await refreshEntitlements()
            return isEntitled
        case .pending:
            lastPurchaseWasPending = true
            return false
        case .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    /// Opens Apple's manage-subscriptions sheet on the active window scene.
    func showManageSubscriptions() async {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else { return }
        try? await AppStore.showManageSubscriptions(in: scene)
    }

    #if DEBUG
    func grantDebugEntitlement() {
        debugEntitled = true
        isEntitled = true
        hasResolvedEntitlements = true
        activePlanName = String(localized: "Developer")
        renewalDate = nil
    }
    #endif

    // MARK: - Private

    private func process(_ result: VerificationResult<Transaction>) async {
        if case .verified(let transaction) = result {
            await transaction.finish()
        }
        await refreshEntitlements()
    }

    /// Re-derives entitlement from `Transaction.currentEntitlements` (subscribed or in grace period only).
    func refreshEntitlements() async {
        var active: Transaction?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  ProductID.all.contains(transaction.productID),
                  transaction.revocationDate == nil,
                  !transaction.isUpgraded else { continue }
            active = transaction
        }
        hasResolvedEntitlements = true
        if debugEntitled { return }
        isEntitled = active != nil
        activePlanName = active.map { Self.planName(for: $0.productID) }
        renewalDate = active?.expirationDate
        willAutoRenew = true
        if let active { await loadRenewalInfo(for: active) }
    }

    private func loadRenewalInfo(for transaction: Transaction) async {
        if products.isEmpty { await loadProducts() }
        guard let item = self.product(transaction.productID),
              let statuses = try? await item.subscription?.status else { return }
        for status in statuses {
            guard case .verified(let info) = status.renewalInfo,
                  case .verified(let current) = status.transaction,
                  current.originalID == transaction.originalID else { continue }
            willAutoRenew = info.willAutoRenew
            renewalDate = current.expirationDate ?? renewalDate
        }
    }

    static func planName(for productID: String) -> String {
        switch productID {
        case ProductID.monthly: String(localized: "Monthly")
        default: String(localized: "Annual")
        }
    }
}
