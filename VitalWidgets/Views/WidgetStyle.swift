import SwiftUI
import WidgetKit
import VitalCore

/// Home Screen widget surface: the card colour plus the soft teal wash from the top.
/// The wash is dropped when the system tints or clears the widget.
struct WidgetBackdrop: View {
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        ZStack {
            Theme.surface
            if renderingMode == .fullColor {
                RadialGradient(
                    colors: [Theme.glowTeal.opacity(0.30), Theme.glowTeal.opacity(0)],
                    center: UnitPoint(x: 0.5, y: -0.1),
                    startRadius: 0,
                    endRadius: 170
                )
            }
        }
    }
}

/// Applies the app's Appearance setting mirrored in the snapshot:
/// "dark" (default), "light", or "system" (follow iOS).
struct SnapshotAppearance: ViewModifier {
    let appearance: String?
    @Environment(\.colorScheme) private var systemScheme

    func body(content: Content) -> some View {
        content.environment(\.colorScheme, resolvedScheme)
    }

    private var resolvedScheme: ColorScheme {
        switch appearance ?? "dark" {
        case "light": .light
        case "system": systemScheme
        default: .dark
        }
    }
}

extension View {
    /// Uppercase tracked widget label (mock-up: 9–11 pt semibold, tracking 1.2).
    func vWidgetLabel(size: CGFloat, color: Color = Theme.textSecondary) -> some View {
        self
            .font(.system(size: size, weight: .semibold))
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    /// Container background + appearance shared by the Home Screen widgets.
    func vHomeWidgetChrome(appearance: String?) -> some View {
        self
            .containerBackground(for: .widget) { WidgetBackdrop() }
            .modifier(SnapshotAppearance(appearance: appearance))
    }
}

/// Copy and band helpers local to the widget target.
enum WidgetCopy {
    static func bandWord(_ band: Band) -> LocalizedStringKey {
        switch band {
        case .thriving: "Thriving"
        case .steady: "Steady"
        case .low: "Low"
        }
    }

    /// The Recovery band from the snapshot, or derived from the score when absent.
    static func recoveryBand(_ snapshot: WidgetSnapshot) -> Band? {
        if let raw = snapshot.band, let band = Band(rawValue: raw) { return band }
        return snapshot.recovery.map { Band(score: $0) }
    }
}

/// Calm empty state for the Home Screen widgets. Never "No data".
struct WidgetEmptyMessage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "sun.max")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Theme.textSecondary)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            Text("Open \(Brand.name) to see today's scores.")
                .font(.vSerif(18))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.leading)
                .lineLimit(4)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
