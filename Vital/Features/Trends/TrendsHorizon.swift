import SwiftUI
import VitalCore

/// Horizon header: coral → teal arc, score bubbles at their positions, the Vitality orb at the centre.
struct TrendsHorizon: View {
    let vitality: Int?
    let band: Band?
    let bubbles: [TrendsBubble]

    @Environment(\.colorScheme) private var colorScheme

    private var arcGradient: LinearGradient {
        LinearGradient(colors: [Theme.low, Theme.steady, Theme.thriving], startPoint: .leading, endPoint: .trailing)
    }

    var body: some View {
        GeometryReader { proxy in
            let geometry = TrendsHorizonGeometry(width: proxy.size.width)
            let positions = geometry.positions(for: bubbles)
            ZStack(alignment: .topLeading) {
                echo(geometry)
                geometry.arc()
                    .stroke(arcGradient, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .blur(radius: 6)
                    .opacity(0.22)
                geometry.arc()
                    .stroke(arcGradient, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                orb
                    .frame(width: proxy.size.width)
                    .padding(.top, geometry.orbCentreY - 44)
                ForEach(bubbles) { bubble in
                    if let point = positions[bubble.kind] {
                        TrendsBubbleView(bubble: bubble)
                            .position(point)
                    }
                }
                TrendsHorizonScale()
                    .padding(.horizontal, geometry.margin)
                    .frame(width: proxy.size.width, height: geometry.height, alignment: .bottom)
                    .padding(.bottom, 0)
            }
            .frame(width: proxy.size.width, height: geometry.height, alignment: .topLeading)
        }
        .aspectRatio(TrendsHorizonGeometry.designWidth / TrendsHorizonGeometry.designHeight, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }

    private func echo(_ geometry: TrendsHorizonGeometry) -> some View {
        SceneView(timeOfDay: .dawn, band: band, colorScheme: colorScheme)
            .frame(width: geometry.width, height: 180 * geometry.scale)
            .clipped()
            .mask {
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: Theme.night, location: 0.4),
                                       .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
            }
            .opacity(0.22)
            .offset(y: 170 * geometry.scale)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var orb: some View {
        VStack(spacing: 0) {
            VitalityOrb(value: vitality, band: band, state: vitality == nil ? .calibrating : .alive, size: 88)
            Group {
                if let vitality {
                    Text("\(vitality)")
                        .font(.vMetricL)
                        .foregroundStyle(Theme.textPrimary)
                        .contentTransition(.numericText())
                } else {
                    Text("Building")
                        .font(.vTitle)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(.top, 14)
            Text("Vitality")
                .vLabelStyle()
                .foregroundStyle(Theme.textSecondary)
                .padding(.top, 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vitality.map { Text("Vitality \($0) out of 100") } ?? Text("Vitality is still building"))
    }
}

/// A glowing icon bubble on the horizon.
struct TrendsBubbleView: View {
    let bubble: TrendsBubble

    private var name: String { VitalsCatalog.name(bubble.kind) }
    private var percent: String { "\(bubble.score)%" }

    var body: some View {
        Image(systemName: bubble.symbol)
            .font(.vBody)
            .foregroundStyle(bubble.colour)
            .frame(width: 40, height: 40)
            .background(Circle().fill(Theme.surfaceRaised))
            .overlay(Circle().strokeBorder(bubble.colour, lineWidth: 1.5))
            .shadow(color: bubble.colour.opacity(0.3), radius: 8)
            .accessibilityElement()
            .accessibilityLabel(Text("\(name), average \(percent)"))
    }
}

/// "NEEDS CARE ←——→ THRIVING"
struct TrendsHorizonScale: View {
    var body: some View {
        HStack(spacing: 10) {
            Text("Needs care").vLabelStyle().foregroundStyle(Theme.low)
            Rectangle().fill(Theme.stroke).frame(height: 1)
            Image(systemName: "arrow.left").font(.vCaption).foregroundStyle(Theme.textTertiary)
            Image(systemName: "arrow.right").font(.vCaption).foregroundStyle(Theme.textTertiary)
            Rectangle().fill(Theme.stroke).frame(height: 1)
            Text("Thriving").vLabelStyle().foregroundStyle(Theme.thriving)
        }
        .padding(.bottom, Theme.Space.l)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Scale from needs care on the left to thriving on the right"))
    }
}
