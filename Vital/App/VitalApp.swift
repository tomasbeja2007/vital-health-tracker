import SwiftUI
import SwiftData

@main
struct VitalApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var services: AppServices

    init() {
        let services = AppServices.shared
        #if DEBUG
        DebugFlags.apply(to: services.settings)
        if DebugFlags.skipPaywall { services.entitlements.grantDebugEntitlement() }
        #endif
        // StoreKit: Transaction.updates listener + current entitlements, before any UI.
        services.entitlements.start()
        _services = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(services)
        }
        .modelContainer(services.modelContainer)
    }
}
