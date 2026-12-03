import SwiftUI
import VitalCore

/// "Health monitor · 5/5 in range" summary row; opens the Health Monitor.
struct VitalsMonitorRow: View {
    let result: HealthMonitorResult
    let day: Date

    private var outsideCount: Int { result.total - result.withinCount }
    private var statusColour: Color { outsideCount == 0 ? Theme.thriving : Theme.steady }

    private var caption: String {
        if result.total == 0 { return String(localized: "Connect a wearable for more vitals") }
        if outsideCount == 0 { return String(localized: "Within range · \(result.withinCount)/\(result.total) metrics") }
        return String(localized: "\(outsideCount) outside your range · \(result.withinCount)/\(result.total) within")
    }

    var body: some View {
        NavigationLink(value: Route.healthMonitor(day)) {
            HStack(spacing: Theme.Space.m) {
                IconChip(systemName: "waveform.path.ecg", tint: statusColour, size: 36)
                VStack(alignment: .leading, spacing: Theme.Space.xs) {
                    Text("Health monitor")
                        .vLabelStyle()
                        .foregroundStyle(Theme.textPrimary)
                    Text(caption)
                        .font(.vCaption)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                checks
                Image(systemName: "chevron.right")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, Theme.Space.l)
            .padding(.vertical, 14)
            .frame(minHeight: 44)
            .glassCard(radius: Theme.Radius.tile)
            .contentShape(.rect(cornerRadius: Theme.Radius.tile))
        }
        .pressable()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Health monitor. \(caption)"))
        .accessibilityHint(Text("Opens the Health monitor"))
    }

    private var checks: some View {
        HStack(spacing: Theme.Space.xs) {
            ForEach(result.items) { item in
                VitalsMonitorMark(isWithin: item.isWithin, size: 18)
            }
        }
    }
}

/// A small check (within) or exclamation (outside) disc. Paired with a word wherever it appears.
struct VitalsMonitorMark: View {
    let isWithin: Bool
    var size: CGFloat = 18

    private var colour: Color { isWithin ? Theme.thriving : Theme.steadyFill }

    var body: some View {
        Image(systemName: isWithin ? "checkmark" : "exclamationmark")
            .font(.vLabel)
            .fontWeight(.bold)
            .foregroundStyle(colour)
            .frame(width: size, height: size)
            .background(Circle().fill(colour.opacity(0.18)))
            .accessibilityHidden(true)
    }
}
