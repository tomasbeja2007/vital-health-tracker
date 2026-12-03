import SwiftUI
import VitalCore

/// Rounded-square icon chip: tint at 16 % behind an SF Symbol (medium weight) in the tint.
struct IconChip: View {
    let systemName: String
    let tint: Color
    var size: CGFloat = 36

    init(systemName: String, tint: Color, size: CGFloat = 36) {
        self.systemName = systemName
        self.tint = tint
        self.size = size
    }

    var body: some View {
        let radius = Theme.Radius.chip * size / 36
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(tint.opacity(0.16))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: systemName)
                    .font(.system(size: size * 0.5, weight: .medium))
                    .foregroundStyle(tint)
            }
            .accessibilityHidden(true)
    }
}

/// Capsule status chip: dot + uppercase word in the colour over a 14 % fill. Always a word, never colour alone.
struct StatusChip: View {
    let text: LocalizedStringKey
    let color: Color

    init(_ text: LocalizedStringKey, color: Color) {
        self.text = text
        self.color = color
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(text)
                .vLabelStyle()
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .frame(minHeight: 24)
        .background(Capsule(style: .continuous).fill(color.opacity(0.14)))
        .accessibilityElement(children: .combine)
    }
}

#Preview("Dark") {
    HStack(spacing: 12) {
        IconChip(systemName: Theme.symbol(for: .hrv), tint: Theme.ink(.hrv))
        StatusChip("Thriving", color: Theme.thriving)
        StatusChip("Sample data", color: Theme.calm)
    }
    .designPreview(.dark)
}

#Preview("Light") {
    HStack(spacing: 12) {
        IconChip(systemName: Theme.symbol(for: .restingHeartRate), tint: Theme.ink(.restingHeartRate), size: 30)
        StatusChip("Low", color: Theme.low)
    }
    .designPreview(.light)
}
