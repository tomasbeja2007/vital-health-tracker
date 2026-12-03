import SwiftUI

/// Section title (uppercase label, secondary) with an optional trailing caption / action + chevron.
struct SectionHeader: View {
    let title: LocalizedStringKey
    let trailing: LocalizedStringKey?
    let action: (() -> Void)?

    init(_ title: LocalizedStringKey, trailing: LocalizedStringKey? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.trailing = trailing
        self.action = action
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title)
                .vLabelStyle()
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailingView
        }
    }

    @ViewBuilder private var trailingView: some View {
        if let trailing, let action {
            Button(action: action) {
                HStack(spacing: 2) {
                    Text(trailing).font(.vCaption)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .medium))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Theme.textSecondary)
                .vHitTarget(vertical: 14)
            }
            .pressable()
        } else if let trailing {
            Text(trailing)
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Glass capsule tooltip above a chart selection: value + date.
struct ChartTooltipPill: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(verbatim: text)
            .font(.caption.weight(.semibold).monospacedDigit())
            .foregroundStyle(Theme.textPrimary)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 10)
            .frame(minHeight: 28)
            .glassCapsule(dense: true)
    }
}

#Preview("Dark") {
    VStack(alignment: .leading, spacing: 20) {
        SectionHeader("What shaped it", trailing: "vs your 30 days")
        SectionHeader("Milestones", trailing: "See all") {}
        ChartTooltipPill("62 ms · Mar 10")
    }
    .designPreview(.dark)
}

#Preview("Light") {
    VStack(alignment: .leading, spacing: 20) {
        SectionHeader("Heart rate zones", trailing: "99 min")
        ChartTooltipPill("78% · Tue")
    }
    .designPreview(.light)
}
