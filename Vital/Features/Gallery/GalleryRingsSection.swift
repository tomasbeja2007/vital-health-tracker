import SwiftUI
import VitalCore

struct GalleryRingsSection: View {
    @State private var score = 84.0

    var body: some View {
        GallerySection("Rings and orb") {
            HStack(alignment: .top, spacing: 16) {
                specimen("Value") {
                    ScoreRing(value: score, color: Theme.sleep, showsDisc: true) { ScoreValueText(value: Int(score)) }
                }
                specimen("Range") {
                    ScoreRing(value: 62, color: Theme.effort, range: 60...85, showsDisc: true) { ScoreValueText(value: 62) }
                }
                specimen("Calibrating") {
                    ScoreRing(value: 0, color: Theme.thriving, state: .calibrating, showsDisc: true) {
                        Text("2 of 4").font(.vCaption).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            HStack(alignment: .top, spacing: 16) {
                specimen("Ghost") {
                    ScoreRing(value: 0, color: Theme.sleep, state: .ghost, showsDisc: true) {
                        Text(verbatim: "–").font(.vMetricL).foregroundStyle(Theme.textPrimary.opacity(0.35))
                    }
                }
                specimen("Dimmed") {
                    ScoreRing(value: 29, color: Theme.low, state: .dimmed) { ScoreValueText(value: 29) }
                }
                specimen("Detail") {
                    ScoreRing(value: 78, color: Theme.thriving, size: 92, lineWidth: 6)
                }
            }
            PillButton("Animate ring", systemImage: "arrow.clockwise") {
                score = score == 84 ? 46 : 84
            }
            HStack(spacing: 20) {
                ForEach([81, 58, 32], id: \.self) { value in
                    VitalityOrb(value: value, band: Band(score: value))
                }
                VitalityOrb(value: nil, band: nil, state: .calibrating)
                VitalityOrb(value: nil, band: nil, state: .dim)
            }
            GalleryCaption("Orb: Vitality 81, 58, 32, calibrating, dim.")
        }
        .foregroundStyle(Theme.textPrimary)
    }

    private func specimen<Ring: View>(_ title: LocalizedStringKey, @ViewBuilder ring: () -> Ring) -> some View {
        VStack(spacing: 10) {
            ring()
            ScoreRingLabel(title)
        }
        .frame(maxWidth: .infinity)
    }
}
