import SwiftUI
import UIKit

/// Onboarding → mandatory paywall → app. Applies the colour scheme once at the root
/// (onboarding + paywall are always dark) and crossfades the whole window on appearance changes.
struct RootView: View {
    @Environment(AppServices.self) private var services
    @Environment(\.scenePhase) private var scenePhase
    @State private var appliedScheme: ColorScheme? = .dark
    @State private var didStart = false

    private enum Phase: Hashable { case onboarding, checking, paywall, app }

    private var phase: Phase {
        if !services.settings.hasCompletedOnboarding { return .onboarding }
        if services.entitlements.isEntitled { return .app }
        // Subscribers must not see the paywall flash while StoreKit reads current entitlements.
        return services.entitlements.hasResolvedEntitlements ? .paywall : .checking
    }

    private var scheme: ColorScheme? { phase == .app ? appliedScheme : .dark }

    var body: some View {
        content
            .animation(.smooth(duration: 0.45), value: phase)
            .preferredColorScheme(scheme)
            .onAppear { appliedScheme = services.settings.preferredColorScheme }
            .onChange(of: services.settings.appearance) {
                let next = services.settings.preferredColorScheme
                AppearanceCrossfade.perform { appliedScheme = next }
            }
            .onChange(of: scenePhase) { _, newPhase in
                guard newPhase == .active, didStart else { return }
                Task { await services.refreshAll() }
            }
            .task {
                guard !didStart else { return }
                didStart = true
                await services.start()
            }
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .onboarding:
            OnboardingFlow(onFinish: { services.settings.hasCompletedOnboarding = true })
                .transition(.opacity)
        case .checking:
            Theme.deepNight
                .ignoresSafeArea()
                .transition(.opacity)
        case .paywall:
            PaywallView()
                .transition(.opacity)
        case .app:
            MainTabView()
                .transition(.opacity)
        }
    }
}

/// Crossfades every window for 0.35 s while the colour scheme flips (no flash, no relaunch).
enum AppearanceCrossfade {
    static func perform(_ change: @escaping @MainActor @Sendable () -> Void) {
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        guard let window = windows.first(where: \.isKeyWindow) ?? windows.first else {
            change()
            return
        }
        UIView.transition(with: window, duration: 0.35, options: [.transitionCrossDissolve, .allowAnimatedContent],
                          animations: { change() }, completion: nil)
    }
}

#Preview("Root") {
    RootView().previewServices()
}
