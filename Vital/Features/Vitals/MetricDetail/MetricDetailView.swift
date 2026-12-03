import SwiftUI
import VitalCore

/// Generic detail for any metric: value, personal range, 7D–1Y chart, about copy and source.
struct MetricDetailView: View {
    let metric: MetricKind
    let day: Date

    @Environment(AppServices.self) private var services
    @Environment(\.dismiss) private var dismiss
    @State private var model: MetricDetailModel

    init(metric: MetricKind, day: Date) {
        self.metric = metric
        self.day = day
        _model = State(initialValue: MetricDetailModel(kind: metric, day: day))
    }

    private var spanOptions: [(MetricDetailSpan, LocalizedStringKey)] {
        MetricDetailSpan.allCases.map { ($0, $0.label) }
    }

    private var tint: Color { model.reading?.tint ?? VitalsCatalog.tint(metric, band: nil) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: LocalizedStringKey(VitalsCatalog.name(metric)), subtitle: VitalsText.shortDay(day)) { dismiss() }
                VStack(alignment: .leading, spacing: 0) {
                    if model.isLoaded {
                        MetricDetailHero(model: model)
                            .padding(.top, Theme.Space.s)
                    } else {
                        SkeletonCard(height: 120)
                    }
                    SegmentedPills(options: spanOptions, selection: $model.span)
                        .padding(.top, 28)
                        .sensoryFeedback(.selection, trigger: model.span)
                    chartCard
                        .padding(.top, Theme.Space.l)
                    MetricAboutCard(kind: metric)
                        .padding(.top, Theme.Space.l)
                    sourceCaption
                        .padding(.top, 14)
                }
                .padding(.horizontal, Theme.margin)
                Color.clear.frame(height: 96)
            }
        }
        .scrollIndicators(.hidden)
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .task(id: model.span) { await model.load(services: services) }
        .animation(.smooth, value: model.isLoaded)
    }

    @ViewBuilder private var chartCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.m) {
            if model.points.count >= 2 {
                MetricDetailChart(points: model.points, band: model.band, tint: tint, span: model.span) { value in
                    model.units.formatWithUnit(value, metric)
                }
                .padding(.top, 36)
                Rectangle().fill(Theme.stroke).frame(height: 1)
                legend
            } else if model.isLoaded {
                Text("Not enough readings in this period yet. \(model.points.count) so far; try a longer range.")
                    .font(.vBody)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, Theme.Space.xl)
            } else {
                SkeletonCard(height: 200)
            }
        }
        .padding(Theme.Space.l)
        .glassCard(radius: Theme.Radius.card)
    }

    private var legend: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(tint.opacity(0.25))
                .frame(width: 14, height: 10)
                .accessibilityHidden(true)
            Text("Your usual band (median ± 1 MAD)")
                .font(.vCaption)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sourceCaption: some View {
        Label {
            Text(model.sourceText)
        } icon: {
            Image(systemName: VitalsCatalog.isScore(metric) ? "sparkles" : "applewatch")
        }
        .font(.vCaption)
        .foregroundStyle(Theme.textSecondary)
    }
}

#Preview("Dark") {
    NavigationStack { MetricDetailView(metric: .hrv, day: Calendar.current.startOfDay(for: .now)) }
        .previewServices()
}

#Preview("Light") {
    NavigationStack { MetricDetailView(metric: .wristTemperature, day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .steady, timeOfDay: .day, scheme: .light)
}
