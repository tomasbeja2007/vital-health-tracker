import Foundation
import Observation
import SwiftData
import VitalCore

/// The app's object graph. Injected once at the root with `.environment(services)`;
/// read with `@Environment(AppServices.self) private var services`.
@Observable
final class AppServices {
    let repository: HealthRepository
    let settings: AppSettings
    let entitlements: EntitlementManager
    let modelContainer: ModelContainer
    let persistence: PersistenceStore

    /// Start of the day shown by Today / Vitals (date pill).
    var selectedDay: Date
    /// Tab roots set this to present Settings as a sheet (MainTabView).
    var showSettings = false
    /// Full-screen in-place overlays (e.g. Today's morning reveal) set this to hide the floating tab bar.
    var hidesTabBar = false

    var isDemoMode: Bool { repository.isDemoMode }

    static let shared = AppServices()

    init(settings: AppSettings = AppSettings(), container: ModelContainer = PersistenceController.makeContainer(),
         entitlements: EntitlementManager = EntitlementManager(), demoMode: Bool? = nil) {
        let persistence = PersistenceStore(container: container)
        let demo = demoMode ?? Self.launchDemoMode
        self.settings = settings
        self.modelContainer = container
        self.persistence = persistence
        self.entitlements = entitlements
        self.repository = HealthRepository(settings: settings, persistence: persistence, demoMode: demo)
        self.selectedDay = Calendar.current.startOfDay(for: .now)
        wire()
    }

    /// Persisted demo choice, or `-VitalDemoData` in DEBUG.
    private static var launchDemoMode: Bool {
        #if DEBUG
        if DebugFlags.demoData { return true }
        #endif
        return UserDefaults.standard.bool(forKey: AppSettings.Keys.demoMode)
    }

    private func wire() {
        repository.onDayChange = { [weak self] old, new in
            guard let self, self.selectedDay == old else { return }
            self.selectedDay = new
        }
        repository.onRefresh = { [weak self] report in
            guard let self else { return }
            Task { await NotificationScheduler.shared.reschedule(settings: self.settings, report: report) }
        }
        settings.onProfileChange = { [weak self] rescore in
            guard let self else { return }
            self.persistence.syncProfile(self.settings.profile, goals: self.settings.goals, wearable: self.settings.wearable)
            if rescore { self.repository.profileDidChange() }
        }
        settings.onAppearanceChange = { [weak self] in
            self?.repository.updateSnapshotAppearance()
        }
    }

    /// First load after launch: authorization status, then a refresh.
    func start() async {
        await repository.checkAuthorizationStatus()
        if settings.trackingSince == nil, repository.isDemoMode || repository.authorizationRequested {
            settings.trackingSince = Calendar.current.startOfDay(for: .now)
        }
        await repository.refresh()
    }

    /// Foreground and background delivery: re-query, rescore, snapshot, reload widgets.
    func refreshAll() async {
        await repository.refresh()
    }

    /// Preview / test services: demo data, entitled, in-memory store, no real defaults touched.
    static func preview(band: Band = .thriving, timeOfDay: TimeOfDay = .dawn) -> AppServices {
        let defaults = UserDefaults(suiteName: "vital.preview") ?? .standard  // check:allow preview-only sandbox, not the App Group
        let settings = AppSettings(defaults: defaults, mirrorsToAppGroup: false)
        settings.hasCompletedOnboarding = true
        settings.profile = ProfileInputs(name: "Jordan", birthYear: 1991)
        settings.forcedTimeOfDay = timeOfDay
        settings.forcedBand = band
        settings.trackingSince = DayMath.adding(days: -400, to: .now, calendar: .current)
        let entitlements = EntitlementManager()
        #if DEBUG
        entitlements.grantDebugEntitlement()
        #endif
        let services = AppServices(settings: settings, container: PersistenceController.makeContainer(inMemory: true),
                                   entitlements: entitlements, demoMode: true)
        services.repository.demoBand = band
        return services
    }
}
