import SwiftUI
import VitalCore

/// Shared shell for Recovery / Sleep / Effort detail: custom nav header, scroll content, tab-bar padding.
struct DetailScreen<Content: View>: View {
    let title: LocalizedStringKey
    let subtitle: String?
    let content: Content
    @Environment(\.dismiss) private var dismiss

    init(title: LocalizedStringKey, subtitle: String?, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: title, subtitle: subtitle, onBack: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.xl) {
                    content
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, Theme.Space.m)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
        }
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Section header + content, 12 pt apart.
struct DetailSection<Content: View>: View {
    let title: LocalizedStringKey
    var trailing: LocalizedStringKey?
    let content: Content

    init(_ title: LocalizedStringKey, trailing: LocalizedStringKey? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.trailing = trailing
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            SectionHeader(title, trailing: trailing)
            content
        }
    }
}

/// Serif insight paragraph from the library (headline in serif, supporting line below).
struct DetailInsightBlock: View {
    let insight: Insight

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            Text(insight.headline)
                .font(.vSerif(19))
                .foregroundStyle(Theme.textPrimary)
            if !insight.body.isEmpty {
                Text(insight.body)
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Hairline between rows inside a card.
struct DetailDivider: View {
    var body: some View {
        Rectangle().fill(Theme.stroke).frame(height: 1)
    }
}

/// Calm placeholder card for a section with nothing to show yet (never a bare "No data").
struct DetailNote: View {
    let symbol: String
    let text: LocalizedStringKey

    var body: some View {
        GlassCard {
            HStack(alignment: .top, spacing: Theme.Space.m) {
                Image(systemName: symbol)
                    .fontWeight(.medium)
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityHidden(true)
                Text(text)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
    }
}
