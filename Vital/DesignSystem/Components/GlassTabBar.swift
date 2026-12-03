import SwiftUI

enum AppTab: Hashable, CaseIterable {
    case today, vitals, trends

    var title: LocalizedStringKey {
        switch self {
        case .today: "Today"
        case .vitals: "Vitals"
        case .trends: "Trends"
        }
    }

    var symbolName: String {
        switch self {
        case .today: "sun.max"
        case .vitals: "waveform.path.ecg"
        case .trends: "chart.line.uptrend.xyaxis"
        }
    }
}

/// Floating glass pill, 64 pt tall, 300 pt wide, three equal tabs; the selected tab sits in a filled
/// glass capsule. Place it with `.overlay(alignment: .bottom)` 24 pt above the bottom edge, over `.tabBarFade()`.
struct GlassTabBar: View {
    @Binding var selection: AppTab

    @Environment(\.colorScheme) private var scheme
    @Namespace private var namespace

    init(selection: Binding<AppTab>) {
        self._selection = selection
    }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
        .padding(6)
        .frame(width: 300, height: 64)
        .background {
            GlassBackground(shape: Capsule(style: .continuous), dense: true)
                .overlay(Capsule(style: .continuous).fill(Theme.surface.opacity(0.35)))
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement(children: .contain)
    }

    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = tab == selection
        return Button {
            withAnimation(.vPress) { selection = tab }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbolName)
                    .font(.system(size: 20, weight: .medium))
                    .frame(height: 24)
                Text(tab.title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { if isSelected { selectedCapsule } }
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var selectedCapsule: some View {
        let palette = GlassPalette(scheme: scheme)
        let shape = Capsule(style: .continuous)
        return shape.fill(palette.strong)
            .overlay(shape.strokeBorder(LinearGradient(colors: [palette.isDark ? palette.edge : Color.clear, Color.clear],
                                                       startPoint: .top, endPoint: .center), lineWidth: 1))
            .matchedGeometryEffect(id: "tab", in: namespace)
    }
}

private struct GlassTabBarPreview: View {
    @State private var tab = AppTab.today
    var body: some View {
        VStack {
            Spacer()
            GlassTabBar(selection: $tab)
        }
    }
}

#Preview("Dark") {
    GlassTabBarPreview().designPreview(.dark)
}

#Preview("Light") {
    GlassTabBarPreview().designPreview(.light)
}
