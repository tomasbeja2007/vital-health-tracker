import SwiftUI

/// Four-node trial timeline (Today · Day 4 · Day 5 · Day 7). Without a free week it shows what stays true.
struct TrialTimeline: View {
    let showsTrial: Bool

    private struct Node: Identifiable {
        let id: Int
        let icon: String
        let title: LocalizedStringKey
        let detail: LocalizedStringKey
    }

    private var nodes: [Node] {
        var list = [
            Node(id: 0, icon: "lock.open.fill", title: "Today",
                 detail: "Unlock everything: three daily scores, every vital, every trend."),
            Node(id: 1, icon: "sparkles", title: "Day 4", detail: "See your first true baselines."),
        ]
        if showsTrial {
            list.append(Node(id: 2, icon: "bell", title: "Day 5", detail: "A reminder before your trial ends."))
            list.append(Node(id: 3, icon: "star", title: "Day 7", detail: "Your trial converts to the annual plan."))
        } else {
            list.append(Node(id: 2, icon: "sun.max", title: "Every morning",
                             detail: "Three scores tuned to you, ready when you wake."))
        }
        return list
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(nodes) { node in
                row(node, isFirst: node.id == 0, isLast: node.id == nodes.count - 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
    }

    private func row(_ node: Node, isFirst: Bool, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 2) {
                Image(systemName: node.icon)
                    .font(.vCaption.weight(.medium))
                    .foregroundStyle(isFirst ? Theme.onAccent : Theme.textSecondary)
                    .frame(width: 28, height: 28)
                    .background(isFirst ? Theme.calm : Theme.surfaceRaised, in: Circle())
                    .shadow(color: isFirst ? Theme.calm.opacity(0.35) : Theme.calm.opacity(0), radius: 8)
                if !isLast {
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.calm, Theme.calm.opacity(0.12)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(node.title)
                    .font(.vBody.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(node.detail)
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
            .padding(.bottom, isLast ? 0 : 14)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TrialTimeline(showsTrial: true)
        .padding()
        .vDeepBackground()
        .previewServices()
}
