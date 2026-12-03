import SwiftUI

/// Scaffold for pushed settings pages: custom glass back header, scrolling content on the app base.
struct SettingsSubpage<Content: View>: View {
    let title: LocalizedStringKey
    let content: Content
    @Environment(\.dismiss) private var dismiss

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            NavHeader(title: title, subtitle: nil, onBack: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    content
                }
                .padding(.horizontal, Theme.margin)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
    }
}
