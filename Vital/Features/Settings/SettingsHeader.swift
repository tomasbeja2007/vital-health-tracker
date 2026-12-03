import SwiftUI
import VitalCore

/// Avatar, name, "Tracking since …" and the Vitality orb, with the sheet's close button.
struct SettingsHeader: View {
    let onClose: () -> Void
    @Environment(AppServices.self) private var services
    @State private var vitality: Int?

    private var name: String { services.settings.profile.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var initials: String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map { String($0) }.joined().uppercased()
    }

    var body: some View {
        HStack(spacing: 16) {
            avatar
            VStack(alignment: .leading, spacing: 2) {
                if name.isEmpty {
                    Text("Your profile").font(.vSerif(21)).foregroundStyle(Theme.textPrimary)
                } else {
                    Text(name).font(.vSerif(21)).foregroundStyle(Theme.textPrimary)
                }
                if let since = services.settings.trackingSince {
                    Text("Tracking since \(since.formatted(.dateTime.month(.abbreviated).year()))")
                        .font(.vCaption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            Spacer(minLength: 8)
            VitalityOrb(value: nil, band: vitality.map { Band(score: $0) }, state: vitality == nil ? .dim : .alive, size: 38)
                .accessibilityHidden(true)
        }
        .padding(.top, 52)
        .overlay(alignment: .topTrailing) { closeButton }
        .task { vitality = await services.repository.trends(endingOn: services.selectedDay).vitality }
    }

    private var avatar: some View {
        Circle()
            .fill(Theme.calm)
            .frame(width: 56, height: 56)
            .overlay {
                if initials.isEmpty {
                    Image(systemName: "person.fill").fontWeight(.medium)
                } else {
                    Text(initials).font(.vTitle)
                }
            }
            .foregroundStyle(Theme.onAccent)
            .accessibilityHidden(true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.vCaption.weight(.medium))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 32, height: 32)
                .glassCard(radius: 16)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
        .accessibilityLabel(Text("Close"))
    }
}
