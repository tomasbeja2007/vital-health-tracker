import SwiftUI
import StoreKit

/// The one-time offer: struck-through regular price, offer price, monthly equivalent and what's included.
struct DownsellOfferCard: View {
    let offer: Product
    let regular: Product?

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("One-time offer")
                    .vLabelStyle()
                    .foregroundStyle(Theme.calm)
                Spacer(minLength: 8)
                if let regular {
                    Text(regular.displayPrice)
                        .font(.vBody.weight(.medium))
                        .strikethrough()
                        .foregroundStyle(Theme.textSecondary)
                        .accessibilityLabel(Text("Usually \(regular.displayPrice)"))
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(offer.displayPrice)
                    .font(.vMetric(39))
                    .foregroundStyle(Theme.textPrimary)
                Text("/year")
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.top, 8)
            Text("\(offer.monthlyEquivalentText) a month, billed yearly. No trial.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 10) {
                included("Three daily scores tuned to your baseline")
                included("Every vital, trend and milestone")
                included("Widgets and gentle check-ins")
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.calm.opacity(0.08), in: shape)
        .overlay { shape.strokeBorder(Theme.calm.opacity(0.6), lineWidth: 1.5) }
        .shadow(color: Theme.calm.opacity(0.12), radius: 16)
    }

    private func included(_ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark")
                .fontWeight(.medium)
                .foregroundStyle(Theme.calm)
            Text(text)
                .font(.vBody)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
