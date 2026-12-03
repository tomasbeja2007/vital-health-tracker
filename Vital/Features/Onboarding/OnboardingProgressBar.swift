import SwiftUI

/// Thin segmented progress across the top of the onboarding conversation.
struct OnboardingProgressBar: View {
    let index: Int
    let total: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<total, id: \.self) { segment in
                Capsule()
                    .fill(segment <= index ? Theme.calm : Theme.stroke)
                    .frame(height: 3)
            }
        }
        .animation(.vLine, value: index)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Step \(index + 1) of \(total)"))
    }
}

#Preview {
    OnboardingProgressBar(index: 3, total: 10)
        .padding()
        .previewServices()
}
