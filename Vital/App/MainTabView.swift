import SwiftUI
import VitalCore

/// Three NavigationStacks (hidden system bars) under the floating glass tab bar.
/// All three stay alive so each tab keeps its scroll position and path.
struct MainTabView: View {
    @Environment(AppServices.self) private var services
    @State private var tab: AppTab = .today
    @State private var paths: [AppTab: [Route]] = [:]

    private static let tabs: [AppTab] = [.today, .vitals, .trends]

    var body: some View {
        @Bindable var services = services
        GeometryReader { proxy in
            ZStack {
                ForEach(Self.tabs, id: \.self) { item in
                    stack(for: item, bottomInset: proxy.safeAreaInsets.bottom)
                        .opacity(item == tab ? 1 : 0)
                        .allowsHitTesting(item == tab)
                        .accessibilityHidden(item != tab)
                }
            }
            .tabBarFade()
            .overlay(alignment: .bottom) {
                if !services.hidesTabBar {
                    GlassTabBar(selection: tabSelection)
                        .padding(.bottom, Theme.Space.xl)
                        .ignoresSafeArea(.container, edges: .bottom)
                        .transition(.opacity)
                }
            }
            .animation(.smooth, value: services.hidesTabBar)
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $services.showSettings) {
            SettingsView()
        }
    }

    /// Scroll content clears the bar: 64 pt bar + 24 pt gap + 8 pt air, measured from the screen edge.
    private static func contentPadding(bottomInset: CGFloat) -> CGFloat {
        max(64 + Theme.Space.xl + Theme.Space.s - bottomInset, Theme.Space.s)
    }

    private func stack(for item: AppTab, bottomInset: CGFloat) -> some View {
        NavigationStack(path: path(for: item)) {
            root(for: item)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    Self.destination(for: route)
                        .toolbar(.hidden, for: .navigationBar)
                }
        }
        .safeAreaPadding(.bottom, Self.contentPadding(bottomInset: bottomInset))
    }

    @ViewBuilder private func root(for item: AppTab) -> some View {
        switch item {
        case .today: TodayView()
        case .vitals: VitalsView()
        case .trends: TrendsView()
        }
    }

    @ViewBuilder static func destination(for route: Route) -> some View {
        switch route {
        case .recovery(let day): RecoveryDetailView(day: day)
        case .sleep(let day): SleepDetailView(day: day)
        case .effort(let day): EffortDetailView(day: day)
        case .metric(let metric, let day): MetricDetailView(metric: metric, day: day)
        case .healthMonitor(let day): HealthMonitorView(day: day)
        }
    }

    private func path(for item: AppTab) -> Binding<[Route]> {
        Binding(get: { paths[item] ?? [] }, set: { paths[item] = $0 })
    }

    /// Re-selecting the current tab pops it to its root.
    private var tabSelection: Binding<AppTab> {
        Binding(get: { tab }, set: { next in
            if next == tab {
                withAnimation(.smooth) { paths[next] = [] }
            } else {
                tab = next
            }
        })
    }
}

#Preview("Dark") {
    MainTabView().previewServices()
}

#Preview("Light · dusk") {
    MainTabView().previewServices(band: .steady, timeOfDay: .dusk, scheme: .light)
}
