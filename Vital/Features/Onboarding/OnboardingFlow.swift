import SwiftUI

/// Conversational onboarding: one line at a time on deep night, always dark.
struct OnboardingFlow: View {
    let onFinish: () -> Void
    @Environment(AppServices.self) private var services
    @State private var model = OnboardingModel()

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var body: some View {
        ZStack {
            if model.step == .welcome {
                WelcomeStep(model: model)
                    .transition(.opacity)
            } else {
                conversation
                    .transition(.opacity)
            }
        }
        .animation(.vLine, value: model.step)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .vDeepBackground()
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: model.lineCount)
    }

    private var conversation: some View {
        VStack(spacing: 0) {
            OnboardingProgressBar(index: model.step.rawValue, total: OnboardingStep.allCases.count)
                .padding(.horizontal, 24)
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    ConversationStack(lines: model.visibleLines)
                    OnboardingStepBody(model: model)
                        .id(model.step)
                        .transition(.opacity.combined(with: .offset(y: 24)))
                }
                .padding(.horizontal, 24)
                .padding(.top, 40)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            OnboardingStepFooter(model: model, onFinish: finish)
                .id(model.step)
                .transition(.opacity)
                .padding(.horizontal, Theme.margin)
                .padding(.bottom, 12)
        }
    }

    private func finish() {
        let settings = services.settings
        settings.profile.name = model.trimmedName
        settings.goals = model.orderedGoals
        settings.wearable = model.wearable
        if settings.trackingSince == nil { settings.trackingSince = Calendar.current.startOfDay(for: .now) }
        settings.hasCompletedOnboarding = true
        onFinish()
    }
}

#Preview("Onboarding") {
    OnboardingFlow(onFinish: {})
        .previewServices()
}
