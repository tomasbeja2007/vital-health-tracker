import SwiftUI
import VitalCore

/// Once-a-day morning reveal: night → dawn, the orb breathes, rings draw Sleep → Recovery → Effort
/// 120 ms apart, digits count up, one light haptic when Recovery lands. Reduce Motion: a plain crossfade.
struct MorningRevealOverlay: View {
    let report: DailyReport
    let onDone: () -> Void

    @Environment(AppServices.self) private var services
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dawn = false
    @State private var breathe = false
    @State private var drawn = [false, false, false]
    @State private var recoveryLanded = false

    private var band: Band? { report.recovery?.band }
    private var morningScene: TimeOfDay { report.timeOfDay == .night ? .dawn : report.timeOfDay }

    var body: some View {
        ZStack(alignment: .top) {
            Theme.night.ignoresSafeArea()
            scene
            VStack(spacing: Theme.Space.xl) {
                Spacer(minLength: Theme.Space.xxl)
                VitalityOrb(value: nil, band: band, state: .alive, size: 96)
                    .scaleEffect(breathe ? 1.06 : 0.96)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Space.s) {
                    Text(TodayFormat.greeting(name: services.settings.profile.name, now: .now, calendar: .current))
                        .font(.vDisplay)
                        .foregroundStyle(Theme.textPrimary)
                    Text(report.headline.headline)
                        .font(.vHeadline)
                        .foregroundStyle(Theme.textSecondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.margin)
                RevealRingsRow(report: report, drawn: drawn)
                Spacer(minLength: Theme.Space.xl)
                Text("Tap to continue")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.bottom, Theme.Space.xxl)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onDone)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text("Double-tap to continue to Today"))
        .sensoryFeedback(.impact(weight: .light), trigger: recoveryLanded)
        .task { await run() }
    }

    private var scene: some View {
        ZStack {
            SceneHeader(timeOfDay: .night, band: band, enabled: services.settings.scenesEnabled)
            SceneHeader(timeOfDay: morningScene, band: band, enabled: services.settings.scenesEnabled)
                .opacity(dawn ? 1 : 0)
        }
        .frame(height: 440)
        .frame(maxWidth: .infinity)
        .clipped()
        .ignoresSafeArea(edges: .top)
        .accessibilityHidden(true)
    }

    private func run() async {
        if reduceMotion {
            dawn = true
            drawn = [true, true, true]
            recoveryLanded = true
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            onDone()
            return
        }
        withAnimation(.easeInOut(duration: 1.2)) { dawn = true }
        withAnimation(.easeInOut(duration: 1.4).repeatCount(3, autoreverses: true)) { breathe = true }
        try? await Task.sleep(for: .milliseconds(350))
        for index in drawn.indices {
            withAnimation(.vRing) { drawn[index] = true }
            try? await Task.sleep(for: .milliseconds(120))
        }
        // The Recovery ring started 240 ms ago; the spring settles visibly ~0.5 s after it starts.
        try? await Task.sleep(for: .milliseconds(300))
        recoveryLanded = true
        try? await Task.sleep(for: .seconds(2.6))
        guard !Task.isCancelled else { return }
        onDone()
    }
}

#Preview("Reveal · Dark") {
    PreviewRevealHost().previewServices(band: .thriving, timeOfDay: .dawn, scheme: .dark)
}

#Preview("Reveal · Light") {
    PreviewRevealHost().previewServices(band: .steady, timeOfDay: .dawn, scheme: .light)
}

/// Loads the preview report from the injected demo services.
private struct PreviewRevealHost: View {
    @Environment(AppServices.self) private var services
    @State private var report: DailyReport?

    var body: some View {
        Group {
            if let report { MorningRevealOverlay(report: report, onDone: {}) } else { Theme.night }
        }
        .task { report = await services.repository.report(for: services.selectedDay) }
    }
}
