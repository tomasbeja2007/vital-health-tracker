import SwiftUI
import VitalCore

/// Which devices feed each metric, and the preferred sleep source (Auto or one source).
struct DataSourcesPage: View {
    @Environment(AppServices.self) private var services
    @State private var sleepSources: [SourceOption] = []
    @State private var metricSources: [MetricSource] = []

    private struct SourceOption: Identifiable, Hashable { let id: String; let name: String }
    private struct MetricSource: Identifiable { let metric: MetricKind; let name: String; var id: String { metric.rawValue } }

    private static let listed: [MetricKind] = [.hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen,
                                               .wristTemperature, .steps, .vo2Max, .weight]

    var body: some View {
        let settings = services.settings
        SettingsSubpage("Data sources") {
            SettingsGroup("Sleep source") {
                SettingsChoiceRow(title: "Automatic", subtitle: Text("The most complete source each night"),
                                  isSelected: settings.profile.preferredSleepSourceID == nil) {
                    settings.profile.preferredSleepSourceID = nil
                }
                ForEach(sleepSources) { source in
                    SettingsDivider()
                    SettingsChoiceRow(title: "\(source.name)",
                                      isSelected: settings.profile.preferredSleepSourceID == source.id) {
                        settings.profile.preferredSleepSourceID = source.id
                    }
                }
            }
            if !metricSources.isEmpty {
                SettingsGroup("Sources by metric") {
                    ForEach(Array(metricSources.enumerated()), id: \.element.id) { index, item in
                        if index > 0 { SettingsDivider() }
                        SettingsRow(icon: nil, title: Self.title(for: item.metric)) {
                            Text(item.name).font(.vBody).foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
            }
            if let note = wearableNote {
                Text(note).font(.vCaption).foregroundStyle(Theme.textSecondary).padding(.horizontal, 4)
            }
        }
        .task { await load() }
        .onDisappear { Task { await services.repository.refresh() } }
    }

    private var wearableNote: LocalizedStringKey? {
        switch services.settings.wearable {
        case "oura": return "Oura data appears here if its Apple Health sync is on."
        case "whoop": return "Whoop data appears here if its Apple Health sync is on."
        case "other": return "Your wearable's data appears here if its Apple Health sync is on."
        default: return nil
        }
    }

    private func load() async {
        let repository = services.repository
        sleepSources = await repository.sleepSources().map { SourceOption(id: $0.id, name: $0.name) }
        var found: [MetricSource] = []
        for metric in Self.listed {
            if let name = await repository.sourceName(for: metric) {
                found.append(MetricSource(metric: metric, name: name))
            }
        }
        metricSources = found
    }

    private static func title(for metric: MetricKind) -> LocalizedStringKey {
        switch metric {
        case .hrv: "Heart rate variability"
        case .restingHeartRate: "Resting heart rate"
        case .respiratoryRate: "Respiratory rate"
        case .bloodOxygen: "Blood oxygen"
        case .wristTemperature: "Wrist temperature"
        case .steps: "Steps"
        case .vo2Max: "Cardio fitness"
        case .weight: "Weight"
        default: "Other"
        }
    }
}
