import SwiftUI

/// Glass segmented control (36 pt): equal segments, the selected one gets a filled capsule.
/// Selection haptic on change.
struct SegmentedPills<T: Hashable>: View {
    let options: [(T, LocalizedStringKey)]
    @Binding var selection: T

    @Environment(\.colorScheme) private var scheme
    @Namespace private var namespace

    init(options: [(T, LocalizedStringKey)], selection: Binding<T>) {
        self.options = options
        self._selection = selection
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                segment(value: options[index].0, title: options[index].1)
            }
        }
        .padding(3)
        .frame(minHeight: 36)
        .glassCapsule()
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func segment(value: T, title: LocalizedStringKey) -> some View {
        let isSelected = value == selection
        return Button {
            withAnimation(.vPress) { selection = value }
        } label: {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: 30)
                .background { if isSelected { selectedCapsule } }
                .vHitTarget(vertical: 7)
        }
        .buttonStyle(PressableStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var selectedCapsule: some View {
        let palette = GlassPalette(scheme: scheme)
        let shape = Capsule(style: .continuous)
        let fill = palette.isDark ? palette.strong : Theme.surface
        return shape.fill(fill)
            .overlay(shape.strokeBorder(LinearGradient(colors: [palette.edge, palette.edge.opacity(0)],
                                                       startPoint: .top, endPoint: .center), lineWidth: 1))
            .shadow(color: palette.isDark ? Color.clear : Theme.textPrimary.opacity(0.08), radius: 2, y: 1)
            .matchedGeometryEffect(id: "selected", in: namespace)
    }
}

private struct SegmentedPillsPreview: View {
    @State private var range = 30
    var body: some View {
        SegmentedPills(options: [(7, "7D"), (30, "30D"), (90, "90D"), (365, "1Y")], selection: $range)
    }
}

#Preview("Dark") {
    SegmentedPillsPreview().designPreview(.dark)
}

#Preview("Light") {
    SegmentedPillsPreview().designPreview(.light)
}
