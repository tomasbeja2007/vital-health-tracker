import SwiftUI

/// One equal-width plan card. The selected card gets a teal edge and a faint glow.
struct PlanCard: View {
    let title: LocalizedStringKey
    let price: String
    let detail: String
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .vLabelStyle()
                    .foregroundStyle(Theme.textSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(price)
                        .font(.vMetric(19))
                        .foregroundStyle(Theme.textPrimary)
                    Text("/mo")
                        .font(.vCaption.weight(.medium))
                        .foregroundStyle(Theme.textSecondary)
                }
                Text(detail)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(isSelected ? Theme.calm.opacity(0.1) : Theme.surfaceRaised.opacity(0.6), in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? Theme.calm : Theme.stroke, lineWidth: isSelected ? 1.5 : 1)
            }
            .shadow(color: isSelected ? Theme.calm.opacity(0.14) : Theme.calm.opacity(0), radius: 10)
            .overlay(alignment: .topTrailing) { badgeView }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(.vPress, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var badgeView: some View {
        if let badge {
            Text(badge)
                .vLabelStyle()
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Theme.calm, in: Capsule())
                .offset(x: -10, y: -10)
        }
    }
}

#Preview {
    HStack(spacing: 10) {
        PlanCard(title: "Annual", price: "$4.99", detail: "$59.99 billed yearly", badge: "7 days free",
                 isSelected: true, action: {})
        PlanCard(title: "Monthly", price: "$9.99", detail: "Billed monthly", badge: nil, isSelected: false, action: {})
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .vDeepBackground()
    .previewServices()
}
