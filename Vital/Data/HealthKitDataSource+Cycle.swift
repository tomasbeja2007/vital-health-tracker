import Foundation
import HealthKit
import VitalCore

/// Per-day columns fetched in parallel, zipped into `DaySummary` values.
nonisolated struct DailyColumns: Sendable {
    var steps: [Date: Double]
    var energy: [Date: Double]
    var exercise: [Date: Double]
    var distance: [Date: Double]
    var resting: [Date: Double]
    var resp: [Date: Double]
    var oxygen: [Date: Double]
    var temp: [Date: Double]
    var vo2: [Date: Double]
    var weight: [Date: Double]
    var maxHR: [Date: Double]
    var hrv: [Date: SourcedValue]
    var cycle: [Date: Int]

    func summary(for day: Date) -> DaySummary {
        DaySummary(day: day, steps: steps[day], activeEnergy: energy[day], exerciseMinutes: exercise[day],
                   distanceMeters: distance[day], restingHeartRate: resting[day], hrv: hrv[day],
                   respiratoryRate: resp[day], bloodOxygen: oxygen[day], wristTemperature: temp[day],
                   vo2Max: vo2[day], weight: weight[day], maxHeartRate: maxHR[day], cycleDay: cycle[day])
    }
}

nonisolated extension HealthKitDataSource {
    /// Menstrual-flow raw value for "none" (HKCategoryValueMenstrualFlow.none).
    private static let flowNone = 5

    /// Cycle day (1 = first flow day) for each day, from flow samples. Looks back 60 days for the last start.
    func cycleDays(from start: Date, to end: Date) async throws -> [Date: Int] {
        let calendar = self.calendar
        let lookback = DayMath.adding(days: -60, to: calendar.startOfDay(for: start), calendar: calendar)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.menstrualFlow),
                                         predicate: HealthKitTypes.samplePredicate(from: lookback, to: end))],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        let flowDays = try await descriptor.result(for: store)
            .filter { $0.value != Self.flowNone }
            .map { calendar.startOfDay(for: $0.startDate) }
        let starts = Self.cycleStarts(Set(flowDays).sorted(), calendar: calendar)
        guard !starts.isEmpty else { return [:] }
        var result: [Date: Int] = [:]
        for day in DayMath.days(from: start, to: end.addingTimeInterval(-1), calendar: calendar) {
            guard let last = starts.last(where: { $0 <= day }) else { continue }
            let index = DayMath.dayCount(from: last, to: day, calendar: calendar) + 1
            if index <= 60 { result[day] = index }
        }
        return result
    }

    /// A flow day starts a cycle when no flow was logged in the 10 days before it.
    private static func cycleStarts(_ days: [Date], calendar: Calendar) -> [Date] {
        var starts: [Date] = []
        var previous: Date?
        for day in days {
            let gap = previous.map { DayMath.dayCount(from: $0, to: day, calendar: calendar) } ?? Int.max
            if gap > 10 { starts.append(day) }
            previous = day
        }
        return starts
    }
}
