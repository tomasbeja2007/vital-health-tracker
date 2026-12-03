import SwiftUI
import VitalCore

/// Full-bleed scene with the top bar, greeting, Vitality orb and the three rings.
struct TodayHero: View {
    let model: TodayModel
    let topInset: CGFloat
    let height: CGFloat
    @Environment(AppServices.self) private var services
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme

    private var calendar: Calendar { .current }
    private var band: Band? { model.ringReport?.recovery?.band }
    private var timeOfDay: TimeOfDay {
        services.settings.forcedTimeOfDay ?? model.report?.timeOfDay ?? TimeOfDay(date: .now, calendar: calendar)
    }
    /// Text over a dusk/night sky stays light even in Light mode (tokens resolved in their Dark variant).
    private var overSceneScheme: ColorScheme {
        let darkSky = timeOfDay == .night || timeOfDay == .dusk
        return services.settings.scenesEnabled && darkSky ? .dark : scheme
    }
    private var orbState: VitalityOrb.State {
        if model.phase != .ready { return .dim }
        return model.calibratingRemaining == nil ? .alive : .calibrating
    }
    private var ringCaption: LocalizedStringKey? {
        if model.showsYesterday { return "Yesterday" }
        if model.isEarlyEstimate { return "Early estimate" }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            TodayTopBar()
                .padding(.top, topInset + Theme.Space.xs)
                .environment(\.colorScheme, overSceneScheme)
            if services.isDemoMode {
                StatusChip("Sample data", color: Theme.calm)
                    .padding(.top, Theme.Space.s)
            }
            greetingRow
                .padding(.top, Theme.Space.l)
                .environment(\.colorScheme, overSceneScheme)
            Spacer(minLength: Theme.Space.xl)
            TodayRingsRow(items: TodayRings.items(for: model), caption: ringCaption)
                .padding(.bottom, Theme.Space.l)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: height)
        .background(alignment: .top) {
            SceneHeader(timeOfDay: timeOfDay, band: band, enabled: services.settings.scenesEnabled)
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityHidden(true)
        }
    }

    private var greetingRow: some View {
        HStack(alignment: .center, spacing: Theme.Space.m) {
            VStack(alignment: .leading, spacing: 6) {
                Text(TodayFormat.longDay(services.selectedDay))
                    .vLabelStyle()
                    .foregroundStyle(Theme.textSecondary)
                Text(TodayFormat.greeting(name: services.settings.profile.name, now: .now, calendar: calendar))
                    .font(.vHeadline)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            if model.phase != .empty && !typeSize.isAccessibilitySize {
                VitalityOrb(value: model.vitality, band: band, state: orbState, size: 60)
                    .accessibilityLabel(orbLabel)
            }
        }
        .padding(.leading, 24)
        .padding(.trailing, 35)
    }

    private var orbLabel: String {
        guard let vitality = model.vitality else { return String(localized: "Vitality, still calibrating") }
        return String(localized: "Vitality \(vitality)")
    }
}
