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
        ZStack {
            ForEach(Self.tabs, id: \.self) { item in
                stack(for: item)
                    .opacity(item == tab ? 1 : 0)
                    .allowsHitTesting(item == tab)
                    .accessibilityHidden(item != tab)
            }
        }
        .tabBarFade()
        .overlay(alignment: .bottom) {
            GlassTabBar(selection: tabSelection)
                .padding(.bottom, Theme.Space.xl)
                .ignoresSafeArea(.keyboard)
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .sheet(isPresented: $services.showSettings) {
            SettingsView()
        }
    }

    private func stack(for item: AppTab) -> some View {
        NavigationStack(path: path(for: item)) {
            root(for: item)
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    Self.destination(for: route)
                        .toolbar(.hidden, for: .navigationBar)
                }
        }
        .safeAreaPadding(.bottom, 64 + Theme.Space.xl)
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
