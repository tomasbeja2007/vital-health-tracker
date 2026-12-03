import SwiftUI

/// "Reading your history…" — a thin gradient bar that runs while the real lifetime queries do (minimum 2.5 s).
struct ReadingHistoryBody: View {
    let model: OnboardingModel
    @Environment(AppServices.self) private var services
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.stroke)
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.glowTeal, Theme.calm], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 4)
            Text("Counting nights and steps on this iPhone.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .task { await run() }
    }

    private func run() async {
        withAnimation(.linear(duration: 2.5)) { progress = 0.9 }
        let clock = ContinuousClock()
        let start = clock.now
        let totals = await services.repository.lifetimeTotals()
        let elapsed = clock.now - start
        let minimum = Duration.seconds(2.5)
        if elapsed < minimum {
            try? await Task.sleep(for: minimum - elapsed)
        }
        guard !Task.isCancelled else { return }
        withAnimation(.easeOut(duration: 0.3)) { progress = 1 }
        try? await Task.sleep(for: .milliseconds(350))
        model.totals = totals
        model.go(.reveal)
    }
}
