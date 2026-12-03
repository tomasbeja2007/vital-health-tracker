import SwiftUI

/// Glow button that confirms on a press-and-hold: fills left → right over `duration`,
/// retracts if released early, success haptic on completion. VoiceOver confirms with a double-tap.
struct HoldToConfirmButton: View {
    let title: LocalizedStringKey
    let duration: Double
    let onComplete: () -> Void

    @State private var progress: Double = 0
    @State private var completed = false
    @State private var completions = 0

    init(_ title: LocalizedStringKey, duration: Double = 1.2, onComplete: @escaping () -> Void) {
        self.title = title
        self.duration = duration
        self.onComplete = onComplete
    }

    var body: some View {
        GlowButtonLabel(title: title, fill: progress)
            .scaleEffect(progress > 0 && !completed ? 0.97 : 1)
            .animation(.vPress, value: progress > 0)
            .onLongPressGesture(minimumDuration: duration, maximumDistance: 40) {
                complete()
            } onPressingChanged: { pressing in
                pressingChanged(pressing)
            }
            .sensoryFeedback(.success, trigger: completions)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(Text("Double-tap to confirm"))
            .accessibilityAction { complete() }
    }

    private func pressingChanged(_ pressing: Bool) {
        if pressing {
            completed = false
            progress = 0
            withAnimation(.linear(duration: duration)) { progress = 1 }
        } else if !completed {
            withAnimation(.easeOut(duration: 0.25)) { progress = 0 }
        }
    }

    private func complete() {
        completed = true
        progress = 1
        completions += 1
        onComplete()
    }
}

#Preview("Dark") {
    HoldToConfirmButton("Hold to begin") {}
        .designPreview(.dark)
}

#Preview("Light") {
    HoldToConfirmButton("Hold to begin", duration: 2) {}
        .designPreview(.light)
}
