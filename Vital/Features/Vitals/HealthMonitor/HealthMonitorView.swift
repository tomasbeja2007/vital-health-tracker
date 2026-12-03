import SwiftUI
import VitalCore

/// The Health monitor: five vitals against your own 30-day range, with 14 nights of history.
struct HealthMonitorView: View {
    let day: Date

    @Environment(AppServices.self) private var services
    @Environment(\.dismiss) private var dismiss
    @State private var model = HealthMonitorModel()

    private var subtitle: String { VitalsText.nightOf(day, calendar: .current) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.xl) {
                NavHeader(title: "Health monitor", subtitle: subtitle) { dismiss() }
                if model.isLoaded {
                    content
                } else {
                    VStack(spacing: Theme.Space.m) {
                        SkeletonCard(height: 200)
                        SkeletonCard(height: 320)
                    }
                    .padding(.horizontal, Theme.margin)
                    .accessibilityLabel(Text("Loading the Health monitor"))
                }
                Color.clear.frame(height: 96)
            }
        }
        .scrollIndicators(.hidden)
        .vScreenBackground()
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .task(id: day) { await model.load(day: day, services: services) }
        .animation(.smooth, value: model.isLoaded)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Theme.Space.xl) {
            if model.total > 0 {
                HealthMonitorSummaryCard(rows: model.rows, withinCount: model.withinCount, total: model.total)
            } else {
                emptyCard
            }
            if model.showsDoctorNote, !model.persistent.isEmpty {
                HealthMonitorDoctorCard(rows: model.persistent)
            }
            if !model.rows.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Space.m) {
                    SectionHeader("Vitals · 14 nights")
                    rowsCard
                }
            }
            if !model.missing.isEmpty {
                VitalsUnavailableGroup(items: model.missing)
            }
            HealthMonitorFootnote()
        }
        .padding(.horizontal, Theme.margin)
    }

    private var rowsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(model.rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Rectangle().fill(Theme.stroke).frame(height: 1)
                }
                HealthMonitorRow(row: row)
            }
        }
        .padding(.horizontal, Theme.Space.l)
        .padding(.vertical, 2)
        .glassCard(radius: Theme.Radius.card)
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: Theme.Space.s) {
            Text("Connect a wearable for more vitals")
                .font(.vHeadline)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text("HRV, resting heart rate, respiratory rate, blood oxygen and wrist temperature come from a watch or ring that syncs to Apple Health.")
                .font(.vBody)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Theme.Radius.card)
    }
}

#Preview("Dark") {
    NavigationStack { HealthMonitorView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices()
}

#Preview("Light") {
    NavigationStack { HealthMonitorView(day: Calendar.current.startOfDay(for: .now)) }
        .previewServices(band: .low, timeOfDay: .night, scheme: .light)
}
