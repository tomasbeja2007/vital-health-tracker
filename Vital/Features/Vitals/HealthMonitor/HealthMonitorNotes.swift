import SwiftUI
import VitalCore

/// Prominent note when a vital has stayed outside its range for three days or more.
struct HealthMonitorDoctorCard: View {
    let rows: [HealthMonitorRowItem]

    private var message: String {
        guard rows.count == 1, let row = rows.first else {
            return String(localized: "\(rows.count) vitals have been outside your usual range for three days or more. If this continues, consider checking in with a doctor.")
        }
        return String(localized: "\(row.reading.name) has been outside your usual range for \(row.outsideDays) days. If this continues, consider checking in with a doctor.")
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.m) {
            Image(systemName: "stethoscope")
                .font(.vTitle)
                .foregroundStyle(Theme.steady)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Space.xs) {
                Text("Worth keeping an eye on")
                    .vLabelStyle()
                    .foregroundStyle(Theme.steady)
                Text(message)
                    .font(.vBody)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Space.l)
        .glassCard(radius: Theme.Radius.card)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.steady.opacity(0.35), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

/// Standing footnote: one night outside is common; three days or more, consider a doctor; wellness, not medical.
struct HealthMonitorFootnote: View {
    var body: some View {
        HStack(alignment: .top, spacing: Theme.Space.m) {
            Image(systemName: "info.circle")
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .accessibilityHidden(true)
            Text("A vital outside your range for a night is common. If one stays outside it for three days or more, consider checking in with a doctor. \(Brand.name) is a wellness app, not a medical device.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Space.l)
        .glassCard(radius: Theme.Radius.card)
        .accessibilityElement(children: .combine)
    }
}
