#if DEBUG
import SwiftUI
import VitalCore

/// DEBUG-only tools: demo data, forced time of day / band, morning reveal, milestones, gallery, onboarding reset.
struct DeveloperSection: View {
    let onDismiss: () -> Void
    @Environment(AppServices.self) private var services
    @State private var showsGallery = false
    @State private var milestoneStates: [MilestoneState] = []
    @State private var showsMilestones = false

    var body: some View {
        @Bindable var bindableServices = services
        let settings = services.settings
        SettingsGroup("Developer") {
            SettingsToggleRow(icon: "testtube.2", title: "Demo data", isOn: $bindableServices.settingsDemoMode)
            SettingsDivider()
            Menu {
                Button("Automatic") { settings.forcedTimeOfDay = nil }
                ForEach(TimeOfDay.allCases, id: \.self) { time in
                    Button(time.rawValue.capitalized) { settings.forcedTimeOfDay = time }
                }
            } label: {
                SettingsRow(icon: "sun.horizon", title: "Time of day") {
                    SettingsChevron(value: settings.forcedTimeOfDay?.rawValue.capitalized ?? String(localized: "Auto"))
                }
            }
            SettingsDivider()
            Menu {
                Button("Automatic") { settings.forcedBand = nil }
                ForEach(Band.allCases, id: \.self) { band in
                    Button(band.rawValue.capitalized) { settings.forcedBand = band }
                }
            } label: {
                SettingsRow(icon: "circle.lefthalf.filled", title: "Recovery band") {
                    SettingsChevron(value: settings.forcedBand?.rawValue.capitalized ?? String(localized: "Auto"))
                }
            }
            SettingsDivider()
            action("sunrise", "Trigger morning reveal") {
                UserDefaults.standard.removeObject(forKey: "lastRevealDay")
                let appServices = services
                onDismiss()
                // A refresh bumps `lastUpdated`, which re-runs Today's load and its reveal check.
                Task { await appServices.refreshAll() }
            }
            SettingsDivider()
            action("diamond", "Unlock all milestones") { Task { await unlockMilestones() } }
            SettingsDivider()
            action("square.grid.2x2", "Component gallery") { showsGallery = true }
            SettingsDivider()
            action("checkmark.seal", "Grant entitlement") { services.entitlements.grantDebugEntitlement() }
            SettingsDivider()
            action("arrow.counterclockwise", "Reset onboarding") {
                settings.hasSeenDownsell = false
                settings.hasCompletedOnboarding = false
                onDismiss()
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showsGallery) { ComponentGallery() }
        .sheet(isPresented: $showsMilestones) { DebugMilestoneSheet(states: milestoneStates) }
    }

    private func action(_ icon: String, _ title: LocalizedStringKey, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            SettingsRow(icon: icon, title: title) { SettingsChevron() }
        }
    }

    /// Unlocks every stone today through the repository (DEBUG helper), then shows the shelf.
    private func unlockMilestones() async {
        let repository = services.repository
        repository.unlockAllMilestones()
        milestoneStates = await repository.milestones()
        showsMilestones = true
    }
}

private struct DebugMilestoneSheet: View {
    let states: [MilestoneState]
    @State private var selected: MilestoneState?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Milestones").font(.vHeadline).foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, Theme.margin)
            MilestoneShelf(states: states) { selected = $0 }
            Spacer()
        }
        .padding(.top, 32)
        .vScreenBackground()
        .fullScreenCover(item: $selected) { state in
            MilestoneRevealView(kind: state.kind, unlockedOn: state.unlockedOn ?? .now)
        }
    }
}

extension AppServices {
    /// Toggle-shaped view of demo mode for the Developer section.
    var settingsDemoMode: Bool {
        get { isDemoMode }
        set {
            let repository = self.repository
            Task { await repository.enableDemoMode(newValue) }
        }
    }
}
#endif
