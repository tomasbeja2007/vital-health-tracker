import SwiftUI

/// The pinned call to action for each onboarding step.
struct OnboardingStepFooter: View {
    let model: OnboardingModel
    let onFinish: () -> Void
    @Environment(AppServices.self) private var services
    @State private var isBusy = false

    var body: some View {
        VStack(spacing: 12) {
            content
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.step {
        case .welcome, .reading:
            EmptyView()
        case .name:
            continueButton(disabled: model.trimmedName.isEmpty) { model.go(.goals) }
        case .goals:
            continueButton { model.go(.wearable) }
        case .wearable:
            continueButton(disabled: model.wearable == nil) { model.go(.health) }
        case .health:
            Text("You can change this any time in Settings → Health.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            GlowButton("Connect Apple Health", action: connectHealth)
                .disabled(isBusy)
        case .reveal:
            RevealFootnote(totals: model.totals)
            continueButton { model.go(.summary) }
        case .summary:
            continueButton { model.go(.notifications) }
        case .notifications:
            GlowButton("Turn on check-ins", action: enableCheckIns)
                .disabled(isBusy)
            Button { model.go(.begin) } label: {
                Text("Not now")
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        case .begin:
            // HoldToConfirmButton plays the success haptic itself.
            HoldToConfirmButton("Hold to begin", onComplete: onFinish)
        }
    }

    private func continueButton(disabled: Bool = false, action: @escaping () -> Void) -> some View {
        GlowButton("Continue", action: action)
            .disabled(disabled)
            .opacity(disabled ? 0.5 : 1)
    }

    private func connectHealth() {
        guard !isBusy else { return }
        isBusy = true
        let repository = services.repository
        Task {
            await repository.requestAuthorization()
            isBusy = false
            model.go(.reading)
        }
    }

    private func enableCheckIns() {
        guard !isBusy else { return }
        isBusy = true
        // Captured up front: this footer is replaced (new identity) as soon as the step advances.
        let settings = services.settings
        let repository = services.repository
        Task {
            let granted = await NotificationScheduler.shared.requestPermission()
            isBusy = false
            model.go(.begin)
            guard granted else { return }
            settings.morningNotification = true
            settings.bedtimeNotification = true
            let report = await repository.report(for: .now)
            await NotificationScheduler.shared.reschedule(settings: settings, report: report)
        }
    }
}

/// "Based on data in Apple Health since Mar 2019." — the honest-maths footnote under the reveal.
private struct RevealFootnote: View {
    let totals: LifetimeTotals?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "info.circle")
                .fontWeight(.medium)
            footnote
        }
        .font(.vCaption)
        .foregroundStyle(Theme.textSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private var footnote: some View {
        if let since = totals?.since, (totals?.nights ?? 0) >= 4 {
            let month = since.formatted(.dateTime.month(.abbreviated).year())
            Text("Based on data in Apple Health since \(month). Counted on this iPhone; nothing was uploaded.")
        } else {
            Text("Counted on this iPhone; nothing was uploaded.")
        }
    }
}
