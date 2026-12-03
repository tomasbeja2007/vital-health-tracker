import SwiftUI
import VitalCore

/// "About this metric": a glass card that expands and collapses.
struct MetricAboutCard: View {
    let kind: MetricKind
    @State private var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.smooth) { isExpanded.toggle() }
            } label: {
                HStack {
                    Text("About this metric")
                        .font(.vBody.weight(.semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer(minLength: Theme.Space.s)
                    Image(systemName: "chevron.down")
                        .font(.vCaption)
                        .foregroundStyle(Theme.textSecondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .pressable()
            .accessibilityValue(isExpanded ? Text("Expanded") : Text("Collapsed"))

            if isExpanded {
                Text(VitalsAboutCopy.text(kind))
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Space.s)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, Theme.Space.s)
        .glassCard(radius: Theme.Radius.card)
        .sensoryFeedback(.selection, trigger: isExpanded)
    }
}
