import SwiftUI

/// A drawn preview of the Health permission sheet in a glowing outline, with a hand-drawn arrow to "Allow".
struct HealthPrimerMock: View {
    let wearable: String?

    private var wearableNote: LocalizedStringKey? {
        switch wearable {
        case "oura": return "Oura data appears here if its Apple Health sync is on."
        case "whoop": return "Whoop data appears here if its Apple Health sync is on."
        case "other": return "Your wearable's data appears here if its Apple Health sync is on."
        default: return nil
        }
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(alignment: .top, spacing: 4) {
                Text("Tap Allow\nhere")
                    .font(.vSerif(15).italic())
                    .foregroundStyle(Theme.calm)
                    .multilineTextAlignment(.trailing)
                HandDrawnArrow()
                    .frame(width: 92, height: 78)
            }
            .padding(.trailing, 4)
            .accessibilityHidden(true)
            dialog
            if let wearableNote {
                Text(wearableNote)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 16)
            }
        }
    }

    private var dialog: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Don't Allow").foregroundStyle(Theme.textSecondary)
                Spacer(minLength: 8)
                Text("Health Access").fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 8)
                Text("Allow")
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.calm)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.calm.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.chip, style: .continuous))
            }
            .font(.vCaption)
            Text("\(Brand.name) would like to read your data")
                .font(.vBody.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
            Text("Sleep, heart and activity, to calculate your daily scores.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.bottom, 10)
            MockToggleRow(icon: "moon.fill", title: "Sleep")
            MockToggleRow(icon: "waveform.path.ecg", title: "Heart rate variability")
            MockToggleRow(icon: "heart.fill", title: "Resting heart rate")
            MockToggleRow(icon: "figure.walk", title: "Steps")
        }
        .padding(16)
        .background(Theme.surface.opacity(0.92), in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.calm.opacity(0.6), lineWidth: 1)
        }
        .shadow(color: Theme.glowTeal.opacity(0.3), radius: 20)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Preview of the Apple Health permission sheet. Choose Allow so \(Brand.name) can read your data."))
    }
}

private struct MockToggleRow: View {
    let icon: String
    let title: LocalizedStringKey

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Theme.stroke).frame(height: 1)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .fontWeight(.medium)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 20)
                Text(title)
                    .font(.vBody.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 8)
                Capsule()
                    .fill(Theme.thriving)
                    .frame(width: 36, height: 22)
                    .overlay(alignment: .trailing) {
                        Circle().fill(Theme.textPrimary).padding(2)
                    }
            }
            .padding(.vertical, 9)
        }
    }
}

/// The hand-drawn arrow from the mock-up (viewBox 120 × 100), scaled to its frame.
private struct HandDrawnArrow: View {
    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / 120
            let sy = geo.size.height / 100
            Path { path in
                path.move(to: CGPoint(x: 6 * sx, y: 20 * sy))
                path.addCurve(to: CGPoint(x: 84 * sx, y: 30 * sy),
                              control1: CGPoint(x: 32 * sx, y: 6 * sy), control2: CGPoint(x: 68 * sx, y: 8 * sy))
                path.addCurve(to: CGPoint(x: 90 * sx, y: 88 * sy),
                              control1: CGPoint(x: 93 * sx, y: 42 * sy), control2: CGPoint(x: 95 * sx, y: 64 * sy))
                path.move(to: CGPoint(x: 78 * sx, y: 76 * sy))
                path.addLine(to: CGPoint(x: 90 * sx, y: 89 * sy))
                path.addLine(to: CGPoint(x: 102 * sx, y: 74 * sy))
            }
            .stroke(Theme.calm, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

#Preview {
    HealthPrimerMock(wearable: "oura")
        .padding(24)
        .vDeepBackground()
        .previewServices()
}
