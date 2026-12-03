import SwiftUI
import VitalCore

struct GalleryArtSection: View {
    @State private var steps = 21_000_000
    @State private var answered = false

    var body: some View {
        GallerySection("Art and onboarding") {
            ForEach(TimeOfDay.allCases, id: \.self) { time in
                SceneHeader(timeOfDay: time, band: .thriving, height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
            }
            SceneHeader(timeOfDay: .dawn, band: nil, enabled: false, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
            GalleryCaption("Scenes: dawn, day, dusk, night; then scenes switched off.")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 12)], spacing: 12) {
                ForEach(MilestoneKind.allCases) { kind in
                    MilestoneStone(kind: kind, unlocked: true, size: 88)
                }
                MilestoneStone(kind: .hrvHigh, unlocked: false, size: 88)
            }
            onboarding
        }
    }

    private var onboarding: some View {
        VStack(alignment: .leading, spacing: 18) {
            ConversationLine("Hi. What should we call you?", isPast: answered)
            ConversationLine("What would you like to understand better?", isPast: false)
            RollingNumber(value: steps, font: .vMetric(44))
            PillButton("Next line", systemImage: "arrow.down") {
                answered.toggle()
                steps += 12_486
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            DeepBackground()
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        )
        .environment(\.colorScheme, .dark)
    }
}
