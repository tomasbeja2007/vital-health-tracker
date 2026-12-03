import Foundation
import StoreKit

/// The three products in the "Vital Pro" subscription group (see `Vital.storekit`).
nonisolated enum ProductID {
    static let annual = "vital.pro.annual"
    static let monthly = "vital.pro.monthly"
    static let annualOffer = "vital.pro.annual.offer"
    static let all: [String] = [annual, monthly, annualOffer]
}

extension Product {
    /// A yearly price divided by twelve, rounded down to the cent, in the product's own currency ("$4.99").
    var monthlyEquivalentText: String {
        var perMonth = price / 12
        var rounded = Decimal()
        NSDecimalRound(&rounded, &perMonth, 2, .down)
        return rounded.formatted(priceFormatStyle)
    }

    /// The free-trial period of the introductory offer, if this product has one.
    var introTrialPeriod: Product.SubscriptionPeriod? {
        guard let offer = subscription?.introductoryOffer, offer.paymentMode == .freeTrial else { return nil }
        return offer.period
    }

    var priceAsDouble: Double { NSDecimalNumber(decimal: price).doubleValue }
}

/// Price comparisons and trial wording shared by the paywall and the downsell.
enum StorePricing {
    /// Whole-percent saving of `product` against `reference` over the same span (nil when not a saving).
    static func savingsPercent(_ product: Product, against reference: Double) -> Int? {
        guard reference > 0 else { return nil }
        let percent = Int(((1 - product.priceAsDouble / reference) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    static func isOneWeek(_ period: Product.SubscriptionPeriod) -> Bool {
        (period.unit == .day && period.value == 7) || (period.unit == .week && period.value == 1)
    }

    /// "7 days", "1 month" — the length of a trial in words.
    static func length(_ period: Product.SubscriptionPeriod) -> String {
        let value = period.value
        switch period.unit {
        case .day:
            return value == 1 ? String(localized: "1 day") : String(localized: "\(value) days")
        case .week:
            return String(localized: "\(value * 7) days")
        case .month:
            return value == 1 ? String(localized: "1 month") : String(localized: "\(value) months")
        case .year:
            return String(localized: "1 year")
        @unknown default:
            return String(localized: "\(value) days")
        }
    }
}
