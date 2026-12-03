import SwiftUI

/// Grouped-glass section: an uppercase label above one glass card of rows.
struct SettingsGroup<Content: View>: View {
    let title: LocalizedStringKey
    let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .vLabelStyle()
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 4)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) { content }
                .padding(.horizontal, 16)
                .glassCard(radius: Theme.Radius.card)
        }
    }
}

/// One row: monochrome icon chip, title, optional subtitle and badge, and a trailing accessory.
struct SettingsRow<Trailing: View>: View {
    let icon: String?
    let title: LocalizedStringKey
    let subtitle: Text?
    let badge: String?
    let iconTint: Color
    let trailing: Trailing

    init(icon: String?, title: LocalizedStringKey, subtitle: Text? = nil, badge: String? = nil,
         iconTint: Color = Theme.textPrimary, @ViewBuilder trailing: () -> Trailing) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.badge = badge
        self.iconTint = iconTint
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                IconChip(systemName: icon, tint: iconTint, size: 28)
            } else {
                Color.clear.frame(width: 28, height: 1)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.vBody.weight(.medium))
                        .foregroundStyle(Theme.textPrimary)
                    if let badge {
                        Text(badge)
                            .vLabelStyle()
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Theme.calm, in: Capsule())
                    }
                }
                if let subtitle {
                    subtitle
                        .font(.vCaption)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
        .padding(.vertical, 10)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

/// Trailing "value ›".
struct SettingsChevron: View {
    var value: String?

    var body: some View {
        HStack(spacing: 6) {
            if let value {
                Text(value).font(.vBody)
            }
            Image(systemName: "chevron.right")
                .font(.vCaption.weight(.medium))
        }
        .foregroundStyle(Theme.textSecondary)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.stroke)
            .frame(height: 1)
            .padding(.leading, 40)
    }
}

/// A row with a teal switch. `isDisabled` greys only the switch, as in the mock-up.
struct SettingsToggleRow: View {
    let icon: String?
    let title: LocalizedStringKey
    let subtitle: Text?
    @Binding var isOn: Bool
    let isDisabled: Bool

    init(icon: String?, title: LocalizedStringKey, subtitle: Text? = nil, isOn: Binding<Bool>, isDisabled: Bool = false) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self._isOn = isOn
        self.isDisabled = isDisabled
    }

    var body: some View {
        SettingsRow(icon: icon, title: title, subtitle: subtitle) {
            Toggle(isOn: $isOn) { Text(title) }
                .labelsHidden()
                .tint(Theme.calm)
                .disabled(isDisabled)
                .opacity(isDisabled ? 0.45 : 1)
        }
    }
}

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
