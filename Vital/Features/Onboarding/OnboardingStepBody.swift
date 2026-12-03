import SwiftUI

/// The step-specific content shown under the conversation.
struct OnboardingStepBody: View {
    let model: OnboardingModel

    var body: some View {
        switch model.step {
        case .welcome:
            EmptyView()
        case .name:
            NameField(model: model)
        case .goals:
            VStack(alignment: .leading, spacing: 16) {
                hint("Choose any. This shapes what you see first.")
                ChoicePillGrid(options: OnboardingOptions.goals, isSelected: { model.goals.contains($0) },
                               onTap: model.toggleGoal)
            }
        case .wearable:
            VStack(alignment: .leading, spacing: 16) {
                hint("This only tunes a few words here and there.")
                ChoicePillGrid(options: OnboardingOptions.wearables, isSelected: { model.wearable == $0 },
                               onTap: { model.wearable = $0 })
            }
        case .health:
            HealthPrimerMock(wearable: model.wearable)
        case .reading:
            ReadingHistoryBody(model: model)
        case .reveal:
            HistoryRevealBody(totals: model.totals ?? LifetimeTotals(nights: 0, steps: 0, since: nil))
        case .summary:
            SummaryBody()
        case .notifications:
            NotificationsPreviewBody()
        case .begin:
            BeginBody()
        }
    }

    private func hint(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.vCaption.weight(.medium))
            .foregroundStyle(Theme.textSecondary)
    }
}

/// Glass text field for the user's first name.
private struct NameField: View {
    @Bindable var model: OnboardingModel
    @FocusState private var focused: Bool

    var body: some View {
        TextField("Your name", text: $model.name)
            .font(.vTitle)
            .foregroundStyle(Theme.textPrimary)
            .tint(Theme.calm)
            .textContentType(.givenName)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.continue)
            .focused($focused)
            .onSubmit {
                if !model.trimmedName.isEmpty { model.go(.goals) }
            }
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            .glassCard(radius: Theme.Radius.card)
            .onAppear { focused = true }
    }
}
