import SwiftUI

/// Plain-language explanation of every score, plus the wellness disclaimer.
struct AboutNumbersPage: View {
    var body: some View {
        SettingsSubpage("About the numbers") {
            Text("Every score compares you with you.")
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
            entry("Sleep", range: "0–100", tint: Theme.sleep,
                  text: "How well last night met your body's need. It weighs time asleep against your sleep need, how efficiently you slept, how steady your bedtime has been, deep and REM sleep when your wearable records stages, and how often you woke.")
            entry("Recovery", range: "0–100%", tint: Theme.thriving,
                  text: "How prepared your body looks for the day, compared with your own normal. It leans most on heart rate variability, then resting heart rate, last night's sleep and breathing rate. Thriving is 67 and above, Steady 34 to 66, Low 33 and below.")
            entry("Effort", range: "0–100%", tint: Theme.effort,
                  text: "How much work your heart did today, from the time spent in each heart-rate zone. Harder zones count for more. On days without heart data it's estimated from movement. The suggested range follows your Recovery.")
            entry("Vitality", range: "0–100", tint: Theme.calm,
                  text: "A slower picture of the last few months: sleep, recovery, daily steps and cardio fitness together. It moves over weeks, not days.")
            entry("Your baseline", range: nil, tint: Theme.textSecondary,
                  text: "Your baseline is the middle of your last 30 days, and your usual range is how far you normally move around it. Until there are 4 nights of data, scores are calibrating. For the first two weeks they're an early estimate.")
            disclaimer
        }
    }

    private func entry(_ title: LocalizedStringKey, range: String?, tint: Color, text: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Circle().fill(tint).frame(width: 8, height: 8)
                Text(title).vLabelStyle().foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 8)
                if let range {
                    Text(range).font(.vCaption.weight(.medium)).foregroundStyle(Theme.textSecondary)
                }
            }
            Text(text)
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Theme.Radius.card)
        .accessibilityElement(children: .combine)
    }

    private var disclaimer: some View {
        HStack(alignment: .top, spacing: 12) {
            IconChip(systemName: "stethoscope", tint: Theme.textPrimary, size: 28)
            Text("\(Brand.name) is a wellness app, not a medical device. It doesn't diagnose, treat or prevent any condition. When a vital sits outside your usual range for three days or more, it says so. If this continues, consider checking in with a doctor.")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 4)
    }
}

#Preview {
    NavigationStack { AboutNumbersPage() }
        .previewServices()
}
