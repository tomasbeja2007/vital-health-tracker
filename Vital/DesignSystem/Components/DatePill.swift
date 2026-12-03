import SwiftUI

/// Glass capsule: ‹ · "Today" / "Mon, Mar 9" · ›. "›" is disabled on today; "‹" when history ends.
/// Selection haptic on every change of `date`.
struct DatePill: View {
    let date: Date
    let isToday: Bool
    let canGoBack: Bool
    let onPrevious: () -> Void
    let onNext: () -> Void

    init(date: Date, isToday: Bool, canGoBack: Bool, onPrevious: @escaping () -> Void, onNext: @escaping () -> Void) {
        self.date = date
        self.isToday = isToday
        self.canGoBack = canGoBack
        self.onPrevious = onPrevious
        self.onNext = onNext
    }

    var body: some View {
        HStack(spacing: 0) {
            chevron("chevron.left", label: "Previous day", enabled: canGoBack, action: onPrevious)
            title
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize()
                .contentTransition(.opacity)
            chevron("chevron.right", label: "Next day", enabled: !isToday, action: onNext)
        }
        .padding(.horizontal, 2)
        .background {
            GlassBackground(shape: Capsule(style: .continuous))
                .frame(height: 36)
        }
        .sensoryFeedback(.selection, trigger: date)
    }

    @ViewBuilder private var title: some View {
        if isToday {
            Text("Today")
        } else {
            Text(date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }

    private func chevron(_ name: String, label: LocalizedStringKey, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .opacity(enabled ? 1 : 0.3)
                .frame(width: 36, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .accessibilityLabel(Text(label))
    }
}

#Preview("Dark") {
    VStack(spacing: 16) {
        DatePill(date: .now, isToday: true, canGoBack: true, onPrevious: {}, onNext: {})
        DatePill(date: Calendar.current.date(byAdding: .day, value: -3, to: .now) ?? .now, isToday: false, canGoBack: true, onPrevious: {}, onNext: {})
    }
    .designPreview(.dark)
}

#Preview("Light") {
    DatePill(date: .now, isToday: true, canGoBack: false, onPrevious: {}, onNext: {})
        .designPreview(.light)
}
