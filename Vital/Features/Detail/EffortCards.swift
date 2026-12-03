import SwiftUI
import VitalCore

/// Five zone bars with bpm bounds, plus how the zones were set.
struct EffortZonesCard: View {
    let effort: EffortResult
    let zones: HeartRateZones

    private var bounds: [Int: ClosedRange<Int>] {
        Dictionary(uniqueKeysWithValues: (1...5).map { ($0, zones.bounds($0)) })
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Space.m) {
                ZoneBars(minutes: effort.zoneMinutes, bounds: bounds)
                Text("Zones use your heart-rate reserve: resting \(Int(zones.resting.rounded())), max \(Int(zones.max.rounded())) bpm.")
                    .font(.vCaption)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Today's workouts: icon, times, duration, average HR, Effort contribution.
struct EffortWorkoutsCard: View {
    let workouts: [WorkoutEffort]

    var body: some View {
        GlassCard {
            VStack(spacing: Theme.Space.l) {
                ForEach(Array(workouts.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { DetailDivider() }
                    EffortWorkoutRow(item: item)
                }
            }
        }
    }
}

struct EffortWorkoutRow: View {
    let item: WorkoutEffort

    private var detail: String {
        let w = item.workout
        let times = "\(TodayFormat.time(w.start))–\(TodayFormat.time(w.end))"
        let minutes = Int(w.minutes.rounded())
        guard let hr = w.averageHeartRate else { return String(localized: "\(times) · \(minutes) min") }
        return String(localized: "\(times) · \(minutes) min · avg \(Int(hr.rounded())) bpm")
    }

    var body: some View {
        HStack(spacing: Theme.Space.m) {
            IconChip(systemName: TodayCopy.workoutSymbol(item.workout.kind), tint: Theme.effort, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(TodayCopy.workout(item.workout.kind)).font(.vTitle).foregroundStyle(Theme.textPrimary)
                Text(detail).font(.vCaption).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Theme.Space.s)
            VStack(alignment: .trailing, spacing: 3) {
                Text(verbatim: "+\(item.effort)%").font(.vMetricM).foregroundStyle(Theme.effort)
                Text("effort").font(.vCaption).foregroundStyle(Theme.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Steps, active energy and exercise minutes against their 30-day baselines.
struct EffortActivityCard: View {
    let summary: DaySummary
    let baselines: [MetricKind: Baseline]

    private static let kinds: [MetricKind] = [.steps, .activeEnergy, .exerciseMinutes]

    var body: some View {
        let present = Self.kinds.filter { summary.value(of: $0) != nil }
        if !present.isEmpty {
            GlassCard(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(present.enumerated()), id: \.element) { index, kind in
                        if index > 0 { DetailDivider() }
                        row(kind, value: summary.value(of: kind) ?? 0)
                    }
                }
                .padding(.horizontal, Theme.Space.l)
            }
        }
    }

    private func row(_ kind: MetricKind, value: Double) -> some View {
        let baseline = baselines[kind]
        let unit = kind == .steps ? "" : TodayCopy.unit(kind)
        let baselineText = baseline.map {
            kind == .steps
                ? String(localized: "30-day: \(VitalFormat.number($0.median))")
                : String(localized: "30-day: \(VitalFormat.number($0.median)) \(unit)")
        } ?? String(localized: "Building your 30-day baseline")
        let delta = baseline.map { b -> BaselineRow.Delta in
            let style: DetailDelta.Style = kind == .exerciseMinutes ? .unit(String(localized: "min")) : .percent
            let flat = kind == .exerciseMinutes ? 5 : b.median * 0.05
            return DetailDelta.make(value: value, baseline: b.median, flatWithin: flat, style: style, higherIsBetter: true)
        }
        return BaselineRow(icon: TodayCopy.symbol(kind), tint: TodayCopy.tint(kind),
                           label: LocalizedStringKey(TodayCopy.metric(kind)), baselineText: baselineText,
                           value: VitalFormat.number(value), unit: unit, delta: delta)
    }
}
