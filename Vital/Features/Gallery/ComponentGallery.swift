import SwiftUI

/// Every design-system component in every state, with a Dark/Light switch. DEBUG / previews only by convention.
struct ComponentGallery: View {
    @State private var dark = true

    var body: some View {
        let scheme: ColorScheme = dark ? .dark : .light
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                header
                GalleryRingsSection()
                GalleryCardsSection()
                GalleryControlsSection()
                GalleryChartsSection()
                GalleryArtSection()
            }
            .padding(.horizontal, Theme.margin)
            .padding(.bottom, 120)
        }
        .scrollIndicators(.hidden)
        .vScreenBackground()
        .environment(\.colorScheme, scheme)
        .animation(.vSheet, value: dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Component gallery")
                .font(.vDisplay)
                .foregroundStyle(Theme.textPrimary)
            SegmentedPills(options: [(true, "Dark"), (false, "Light")], selection: $dark)
                .frame(maxWidth: 220)
        }
        .padding(.top, 16)
    }
}

/// A titled block in the gallery.
struct GallerySection<Content: View>: View {
    let title: LocalizedStringKey
    private let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title)
            content
        }
    }
}

/// A caption under a gallery specimen.
struct GalleryCaption: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.caption2)
            .foregroundStyle(Theme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Dark") {
    ComponentGallery()
}

#Preview("Light") {
    ComponentGallery()
        .preferredColorScheme(.light)
}
