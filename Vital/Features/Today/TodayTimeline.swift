import SwiftUI
import VitalCore

/// Last night's sleep, each workout today, then a compact steps · active energy row.
struct TodayTimeline: View {
    let report: DailyReport
    /// Calibrating days show the duration in the sleep block instead of a score.
    var showsScores = true

    private var activityText: String? {
        let steps = report.summary?.steps
        let energy = report.summary?.activeEnergy
        switch (steps, energy) {
        case let (s?, e?):
            return String(localized: "\(VitalFormat.number(s)) steps · \(VitalFormat.number(e)) kcal active")
        case let (s?, nil):
            return String(localized: "\(VitalFormat.number(s)) steps")
        case let (nil, e?):
            return String(localized: "\(VitalFormat.number(e)) kcal active")
        default:
            return nil
        }
    }

    var body: some View {
        GlassCard(padding: 0) {
            VStack(spacing: 0) {
                if let night = report.night {
                    NavigationLink(value: Route.sleep(report.day)) { sleepRow(night) }
                        .buttonStyle(.plain)
                }
                ForEach(report.workouts) { workout in
                    if report.night != nil || workout.id != report.workouts.first?.id { divider }
                    NavigationLink(value: Route.effort(report.day)) { workoutRow(workout) }
                        .buttonStyle(.plain)
                }
                if let activityText {
                    if report.night != nil || !report.workouts.isEmpty { divider }
                    TodayActivityRow(text: activityText)
                }
            }
            .padding(.horizontal, Theme.Space.l)
            .padding(.vertical, Theme.Space.xs)
        }
    }

    private var divider: some View {
        Rectangle().fill(Theme.stroke).frame(height: 1)
    }

    private func sleepRow(_ night: NightSleep) -> some View {
        let score = showsScores ? report.sleep?.score : nil
        let blockText = score.map { "\($0)" } ?? TodayFormat.duration(night.asleepMinutes)
        let efficiency = Int((night.efficiency * 100).rounded())
        return TodayTimelineRow(
            symbol: "moon.fill", blockText: blockText, color: Theme.sleep,
            title: String(localized: "Sleep"),
            detail: String(localized: "\(TodayFormat.duration(night.asleepMinutes)) asleep · \(efficiency)% efficient"),
            start: night.bedtime, end: night.wakeTime)
    }

    private func workoutRow(_ item: WorkoutEffort) -> some View {
        let w = item.workout
        let minutes = Int(w.minutes.rounded())
        let detail = w.averageHeartRate.map {
            String(localized: "\(minutes) min · avg \(Int($0.rounded())) bpm")
        } ?? String(localized: "\(minutes) min")
        return TodayTimelineRow(
            symbol: TodayCopy.workoutSymbol(w.kind), blockText: "+\(item.effort)%", color: Theme.effort,
            title: TodayCopy.workout(w.kind), detail: detail, start: w.start, end: w.end)
    }
}

struct TodayTimelineRow: View {
    let symbol: String
    let blockText: String
    let color: Color
    let title: String
    let detail: String
    let start: Date
    let end: Date

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.vCaption).fontWeight(.medium)
                Text(verbatim: blockText).font(.vMetric(15)).minimumScaleFactor(0.8).lineLimit(1)
            }
            .foregroundStyle(Theme.night)
            .frame(width: 52, height: 52)
            .background(color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.vTitle).foregroundStyle(Theme.textPrimary)
                Text(detail).font(.vCaption).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Theme.Space.s)
            HStack(spacing: 10) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(TodayFormat.time(start))
                    Text(TodayFormat.time(end))
                }
                .font(.vMetric(15))
                .foregroundStyle(Theme.textPrimary)
                RoundedRectangle(cornerRadius: 1, style: .continuous).fill(color).frame(width: 2)
            }
            .fixedSize()
        }
        .padding(.vertical, Theme.Space.m)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(title), \(detail), \(TodayFormat.time(start)) to \(TodayFormat.time(end))"))
        .accessibilityAddTraits(.isButton)
    }
}

struct TodayActivityRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "figure.walk")
                .font(.vBody).fontWeight(.medium)
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 52)
            Text(text)
                .font(.vBody)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Space.m)
        .accessibilityElement(children: .combine)
    }
}
