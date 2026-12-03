import SwiftUI

/// 36 pt orb-gradient circle with initials (44 pt hit target). Opens profile & settings.
struct AvatarButton: View {
    let initials: String
    let action: () -> Void

    @Environment(\.colorScheme) private var scheme

    init(initials: String, action: @escaping () -> Void) {
        self.initials = initials
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(LinearGradient(stops: [.init(color: Theme.orbTeal, location: 0),
                                             .init(color: Theme.orbLavender, location: 0.55),
                                             .init(color: Theme.orbPeach, location: 1)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(Circle().strokeBorder(GlassPalette(scheme: scheme).paper.opacity(0.35), lineWidth: 1.5))
                .overlay {
                    Text(verbatim: initials)
                        .font(.footnote.weight(.semibold))
                        .tracking(0.3)
                        .foregroundStyle(Theme.onAccent)
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
                .frame(width: 36, height: 36)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .pressable()
        .accessibilityLabel(Text("Profile and settings"))
    }
}

#Preview("Dark") {
    AvatarButton(initials: "JL") {}
        .designPreview(.dark)
}

#Preview("Light") {
    AvatarButton(initials: "JL") {}
        .designPreview(.light)
}
