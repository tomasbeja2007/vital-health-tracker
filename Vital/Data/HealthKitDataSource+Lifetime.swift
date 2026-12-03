import Foundation
import HealthKit
import VitalCore

nonisolated extension HealthKitDataSource {
    /// Lifetime totals for the onboarding reveal: nights with sleep (by wake day), total steps
    /// (monthly cumulative sums, so iPhone + Watch are de-duplicated), and the first recorded day.
    func lifetimeTotals() async throws -> LifetimeTotals {
        let calendar = self.calendar
        let now = Date.now
        let start = DayMath.adding(days: -365 * 12, to: calendar.startOfDay(for: now), calendar: calendar)
        do {
            async let months = monthlySteps(from: start, to: now)
            async let nightDays = sleepNightDays(from: start, to: now)
            let (stepMonths, nights) = try await (months, nightDays)
            let steps = stepMonths.values.reduce(0, +)
            let firstSteps = stepMonths.filter { $0.value > 0 }.keys.min()
            let since = [firstSteps, nights.min()].compactMap { $0 }.min()
            return LifetimeTotals(nights: nights.count, steps: steps, since: since)
        } catch {
            throw HealthKitTypes.mapped(error)
        }
    }

    private func monthlySteps(from start: Date, to end: Date) async throws -> [Date: Double] {
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: HKQuantityType(.stepCount), predicate: HealthKitTypes.samplePredicate(from: start, to: end)),
            options: .cumulativeSum,
            anchorDate: start,
            intervalComponents: DateComponents(month: 1)
        )
        let collection = try await descriptor.result(for: store)
        var result: [Date: Double] = [:]
        for stats in collection.statistics() {
            if let sum = stats.sumQuantity() { result[stats.startDate] = sum.doubleValue(for: .count()) }
        }
        return result
    }

    /// Distinct wake days with any asleep sample. A sample belongs to the day it ends on, shifted
    /// 10 hours so evening samples (18:00–24:00) count toward the next morning.
    private func sleepNightDays(from start: Date, to end: Date) async throws -> Set<Date> {
        let calendar = self.calendar
        let samples = try await sleepSamples(from: start, to: end)
        var days = Set<Date>()
        for sample in samples where sample.stage.isAsleep {
            let shifted = calendar.date(byAdding: .hour, value: 10, to: sample.end) ?? sample.end
            days.insert(calendar.startOfDay(for: shifted))
        }
        return days
    }
}
