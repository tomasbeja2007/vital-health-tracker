import SwiftUI
import VitalCore

/// Vitals tab root: data headline, Health monitor summary and the stacked tinted cards.
struct VitalsView: View {
    @Environment(AppServices.self) private var services
    @State private var model = VitalsModel()

    private var loadKey: VitalsLoadKey {
        VitalsLoadKey(day: services.selectedDay,
                      imperial: VitalsUnits(mode: services.settings.units).imperial,
                      goals: services.settings.goals,
                      updated: services.repository.lastUpdated)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VitalsTopBar()
                Group {
                    if model.isLoaded {
                        content
                    } else {
                        VitalsSkeleton()
                            .padding(.top, Theme.Space.l)
                    }
                }
                .padding(.horizontal, Theme.margin)
                Color.clear.frame(height: 120)
            }
        }
        .scrollIndicators(.hidden)
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .task(id: loadKey) {
            await model.load(services: services)
        }
        .animation(.smooth, value: model.isLoaded)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(model.headline)
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Theme.Space.m)
                .accessibilityAddTraits(.isHeader)
            if model.isEarlyEstimate {
                Text("Early estimate · your ranges firm up after 14 nights.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.top, Theme.Space.s)
            }
            if let monitor = model.monitor {
                VitalsMonitorRow(result: monitor, day: services.selectedDay)
                    .padding(.top, Theme.Space.l)
            }
            LazyVStack(spacing: 10) {
                ForEach(model.cards) { item in
                    VitalsCardLink(item: item)
                }
            }
            .padding(.top, Theme.Space.l)
            if !model.missing.isEmpty {
                VitalsUnavailableGroup(items: model.missing)
                    .padding(.top, 20)
            }
        }
    }
}

#Preview("Dark") {
    NavigationStack { VitalsView() }
        .previewServices()
}

#Preview("Light") {
    NavigationStack { VitalsView() }
        .previewServices(band: .steady, timeOfDay: .day, scheme: .light)
}
