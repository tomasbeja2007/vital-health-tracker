import SwiftUI

/// The running conversation: the newest line is bright; earlier lines dim, blur and slide up.
struct ConversationStack: View {
    let lines: [OnboardingLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                row(line, distanceFromEnd: lines.count - 1 - index)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 24)),
                        removal: .opacity.combined(with: .offset(y: -24))
                    ))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.vLine, value: lines.map(\.id))
    }

    @ViewBuilder
    private func row(_ line: OnboardingLine, distanceFromEnd: Int) -> some View {
        let fade: Double = distanceFromEnd >= 3 ? 0.5 : 1
        switch line.kind {
        case .prompt(let text):
            ConversationLine(text, isPast: distanceFromEnd > 0)
                .opacity(fade)
                .accessibilityHidden(distanceFromEnd > 0)
        case .answer(let text):
            Text(text)
                .font(.vBody.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Theme.surfaceRaised, in: Capsule())
                .opacity(0.35 * fade)
                .blur(radius: 1.5)
                .accessibilityHidden(true)
        }
    }
}
