import SwiftUI
import VitalCore

/// Restorative · consistency · sleep debt · interruptions · respiratory rate, each with its baseline.
struct SleepMetricsCard: View {
    struct Row: Identifiable {
        var id: String
        var icon: String
        var tint: Color
        var label: LocalizedStringKey
        var baselineText: String
        var value: String
        var unit: String
        var delta: BaselineRow.Delta?
    }

    let rows: [Row]

    init(night: NightSleep, result: SleepResult?, history: [NightSleep], respiratory: Double?, respiratoryBaseline: Baseline?) {
        let others = history.filter { $0.wakeDay != night.wakeDay }
        var rows: [Row] = []
        if night.hasStages {
            rows.append(Self.restorative(night, others: others.filter(\.hasStages)))
        }
        if let result {
            let consistency = result.consistencyPercent.map { "\($0)" } ?? "–"
            rows.append(Row(id: "consistency", icon: "calendar", tint: Theme.sleep, label: "Consistency",
                            baselineText: String(localized: "Bedtime and wake, last 7 days"),
                            value: consistency, unit: result.consistencyPercent == nil ? "" : "%", delta: nil))
            rows.append(Row(id: "debt", icon: "bed.double", tint: Theme.sleep, label: "Sleep debt",
                            baselineText: String(localized: "Need \(TodayFormat.duration(result.needMinutes))"),
                            value: VitalFormat.number(result.debtMinutes), unit: String(localized: "min"), delta: nil))
        }
        rows.append(Self.interruptions(night, others: others))
        if let respiratory {
            rows.append(Self.respiratory(respiratory, baseline: respiratoryBaseline))
        }
        self.rows = rows
    }

    var body: some View {
        GlassCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    if index > 0 { DetailDivider() }
                    BaselineRow(icon: row.icon, tint: row.tint, label: row.label, baselineText: row.baselineText,
                                value: row.value, unit: row.unit, delta: row.delta)
                }
            }
            .padding(.horizontal, Theme.Space.l)
        }
    }

    private static func restorative(_ night: NightSleep, others: [NightSleep]) -> Row {
        let minutes = night.restorativeMinutes
        let share = night.asleepMinutes > 0 ? Int((minutes / night.asleepMinutes * 100).rounded()) : 0
        let median = Stats.median(others.map(\.restorativeMinutes))
        let baselineText = median.map { String(localized: "30-day: \(TodayFormat.duration($0)) · tonight \(share)% of sleep") }
            ?? String(localized: "\(share)% of sleep")
        let delta = median.map {
            DetailDelta.make(value: minutes, baseline: $0, flatWithin: 10, style: .unit(String(localized: "min")),
                             higherIsBetter: true)
        }
        return Row(id: "restorative", icon: "sparkles", tint: Theme.sleep, label: "Restorative",
                   baselineText: baselineText, value: TodayFormat.duration(minutes), unit: "", delta: delta)
    }

    private static func interruptions(_ night: NightSleep, others: [NightSleep]) -> Row {
        let count = Double(night.interruptions)
        let median = Stats.median(others.map { Double($0.interruptions) })
        let baselineText = median.map { String(localized: "30-day: \(VitalFormat.number($0)) per night") }
            ?? String(localized: "Awake spells over 5 minutes")
        let delta = median.map {
            DetailDelta.make(value: count, baseline: $0, flatWithin: 0.5, style: .plain(digits: 0), higherIsBetter: false)
        }
        return Row(id: "interruptions", icon: "bell", tint: Theme.stageAwake, label: "Interruptions",
                   baselineText: baselineText, value: VitalFormat.number(count), unit: String(localized: "wakes"), delta: delta)
    }

    private static func respiratory(_ value: Double, baseline: Baseline?) -> Row {
        let baselineText = baseline.map { String(localized: "30-day: \(VitalFormat.number($0.median, digits: 1)) br/min") }
            ?? String(localized: "Building your 30-day baseline")
        let delta = baseline.map {
            DetailDelta.make(value: value, baseline: $0.median, flatWithin: $0.spread * 0.5, style: .plain(digits: 1),
                             higherIsBetter: nil)
        }
        return Row(id: "resp", icon: "lungs", tint: Theme.ink(.respiratoryRate), label: "Respiratory rate",
                   baselineText: baselineText, value: VitalFormat.number(value, digits: 1),
                   unit: String(localized: "br/min"), delta: delta)
    }
}
