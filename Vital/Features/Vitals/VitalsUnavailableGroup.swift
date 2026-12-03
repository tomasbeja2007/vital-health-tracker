import SwiftUI
import VitalCore

/// Collapsed "Not available · n" group with a one-line hint per metric.
struct VitalsUnavailableGroup: View {
    let items: [VitalsMissingItem]
    @State private var isExpanded = false

    private var summary: String {
        if isExpanded || items.count > 1 { return String(localized: "Tap to see what each one needs.") }
        return items.first?.hint ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.smooth) { isExpanded.toggle() }
            } label: {
                header
            }
            .pressable()
            .accessibilityLabel(Text("Not available, \(items.count) metrics"))
            .accessibilityValue(isExpanded ? Text("Expanded") : Text("Collapsed"))

            if isExpanded {
                ForEach(items) { item in
                    VitalsMissingRow(item: item)
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Space.l)
        .padding(.vertical, 14)
        .glassCard(radius: Theme.Radius.tile)
        .sensoryFeedback(.selection, trigger: isExpanded)
    }

    private var header: some View {
        HStack(spacing: Theme.Space.m) {
            IconChip(systemName: VitalsCatalog.symbol(items.first?.kind ?? .cycleDay), tint: Theme.textSecondary, size: 36)
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                Text("Not available · \(items.count)")
                    .vLabelStyle()
                    .foregroundStyle(Theme.textSecondary)
                Text(summary)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.down")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .rotationEffect(.degrees(isExpanded ? 180 : 0))
        }
        .frame(minHeight: 44)
        .contentShape(.rect)
    }
}

/// One unavailable metric: icon, name and the hint.
struct VitalsMissingRow: View {
    let item: VitalsMissingItem

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.m) {
            Image(systemName: VitalsCatalog.symbol(item.kind))
                .font(.vBody)
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(VitalsCatalog.name(item.kind))
                    .font(.vBody.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(item.hint)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, Theme.Space.m)
        .accessibilityElement(children: .combine)
    }
}
