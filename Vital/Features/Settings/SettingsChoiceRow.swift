import SwiftUI

/// A selectable row with a checkmark, used by choice pages (icon, units, sleep source).
struct SettingsChoiceRow: View {
    let icon: String?
    let title: LocalizedStringKey
    let subtitle: Text?
    let isSelected: Bool
    let action: () -> Void

    init(icon: String? = nil, title: LocalizedStringKey, subtitle: Text? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            SettingsRow(icon: icon, title: title, subtitle: subtitle) {
                Image(systemName: "checkmark")
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.calm)
                    .opacity(isSelected ? 1 : 0)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: isSelected)
    }
}
