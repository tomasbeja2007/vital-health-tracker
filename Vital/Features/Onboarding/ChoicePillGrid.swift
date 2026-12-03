import SwiftUI

/// Two columns of glass answer pills (one column at accessibility sizes). Selected pills glow teal.
struct ChoicePillGrid: View {
    let options: [ChoiceOption]
    let isSelected: (String) -> Bool
    let onTap: (String) -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 10), count: count)
    }

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(options) { option in
                ChoicePill(option: option, isOn: isSelected(option.id)) { onTap(option.id) }
            }
        }
        .sensoryFeedback(.selection, trigger: options.filter { isSelected($0.id) }.map(\.id))
    }
}

private struct ChoicePill: View {
    let option: ChoiceOption
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: option.systemImage)
                    .fontWeight(.medium)
                    .foregroundStyle(isOn ? Theme.calm : Theme.textSecondary)
                Text(option.title)
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(isOn ? Theme.calm.opacity(0.16) : Theme.surfaceRaised.opacity(0.7), in: Capsule())
            .overlay {
                Capsule().strokeBorder(isOn ? Theme.calm.opacity(0.65) : Theme.stroke, lineWidth: isOn ? 1.5 : 1)
            }
            .shadow(color: isOn ? Theme.calm.opacity(0.16) : Theme.calm.opacity(0), radius: 8)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.vPress, value: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview {
    ChoicePillGrid(options: OnboardingOptions.goals, isSelected: { $0 == "sleep" }, onTap: { _ in })
        .padding()
        .vDeepBackground()
        .previewServices()
}
