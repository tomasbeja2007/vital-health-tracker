import Foundation
import HealthKit
import VitalCore

/// Daily summaries: sums via statistics collections (.cumulativeSum, anchored at local midnight, so
/// HealthKit de-duplicates iPhone + Watch), discrete averages for vitals, HRV per source.
nonisolated extension HealthKitDataSource {
    nonisolated enum Statistic: Sendable { case sum, average, maximum }

    func daySummaries(from start: Date, to end: Date) async throws -> [DaySummary] {
        do {
            async let steps = dailyValues(.stepCount, .sum, .count(), from: start, to: end)
            async let energy = dailyValues(.activeEnergyBurned, .sum, .kilocalorie(), from: start, to: end)
            async let exercise = dailyValues(.appleExerciseTime, .sum, .minute(), from: start, to: end)
            async let distance = dailyValues(.distanceWalkingRunning, .sum, .meter(), from: start, to: end)
            async let resting = dailyValues(.restingHeartRate, .average, HealthKitTypes.bpm, from: start, to: end)
            async let resp = dailyValues(.respiratoryRate, .average, HealthKitTypes.bpm, from: start, to: end)
            async let oxygen = dailyValues(.oxygenSaturation, .average, .percent(), from: start, to: end)
            async let temp = dailyValues(.appleSleepingWristTemperature, .average, .degreeCelsius(), from: start, to: end)
            async let vo2 = dailyValues(.vo2Max, .average, HealthKitTypes.vo2, from: start, to: end)
            async let weight = dailyValues(.bodyMass, .average, .gramUnit(with: .kilo), from: start, to: end)
            async let maxHR = dailyMaxHeartRates(from: start, to: end)
            async let hrv = dailyHRV(from: start, to: end)
            async let cycle = cycleDays(from: start, to: end)

            let columns = try await DailyColumns(
                steps: steps, energy: energy, exercise: exercise, distance: distance, resting: resting,
                resp: resp, oxygen: oxygen, temp: temp, vo2: vo2, weight: weight, maxHR: maxHR, hrv: hrv, cycle: cycle
            )
            return DayMath.days(from: start, to: end.addingTimeInterval(-1), calendar: calendar).map(columns.summary)
        } catch {
            throw HealthKitTypes.mapped(error)
        }
    }

    func dailyMaxHeartRates(from start: Date, to end: Date) async throws -> [Date: Double] {
        try await dailyValues(.heartRate, .maximum, HealthKitTypes.bpm, from: start, to: end)
    }

    /// One value per local day from a statistics collection anchored at local midnight.
    func dailyValues(_ id: HKQuantityTypeIdentifier, _ statistic: Statistic, _ unit: HKUnit,
                     from start: Date, to end: Date) async throws -> [Date: Double] {
        let calendar = self.calendar
        let anchor = calendar.startOfDay(for: start)
        let options: HKStatisticsOptions = switch statistic {
        case .sum: .cumulativeSum
        case .average: .discreteAverage
        case .maximum: .discreteMax
        }
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: HKQuantityType(id), predicate: HealthKitTypes.samplePredicate(from: anchor, to: end)),
            options: options,
            anchorDate: anchor,
            intervalComponents: DateComponents(day: 1)
        )
        let collection = try await descriptor.result(for: store)
        var values: [Date: Double] = [:]
        for stats in collection.statistics() {
            let quantity: HKQuantity? = switch statistic {
            case .sum: stats.sumQuantity()
            case .average: stats.averageQuantity()
            case .maximum: stats.maximumQuantity()
            }
            guard let quantity else { continue }
            var value = quantity.doubleValue(for: unit)
            if id == .oxygenSaturation { value *= 100 }   // HealthKit stores SpO2 as a 0–1 fraction.
            values[calendar.startOfDay(for: stats.startDate)] = value
        }
        return values
    }

    /// Per-day HRV from one source: the source that wrote most HRV overall when it has data that day,
    /// otherwise that day's most frequent source. Sources are never averaged together.
    func dailyHRV(from start: Date, to end: Date) async throws -> [Date: SourcedValue] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(.heartRateVariabilitySDNN),
                                         predicate: HealthKitTypes.samplePredicate(from: start, to: end))],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        let unit = HealthKitTypes.milliseconds
        let calendar = self.calendar
        let readings = try await descriptor.result(for: store).map { sample in
            HRVReading(day: calendar.startOfDay(for: sample.startDate),
                       source: HealthSource(id: sample.sourceRevision.source.bundleIdentifier,
                                            name: sample.sourceRevision.source.name),
                       value: sample.quantity.doubleValue(for: unit))
        }
        return HRVReading.dominantPerDay(readings)
    }
}

/// One HRV sample, already mapped.
nonisolated struct HRVReading: Sendable {
    var day: Date
    var source: HealthSource
    var value: Double

    static func dominantPerDay(_ readings: [HRVReading]) -> [Date: SourcedValue] {
        let overall = Dictionary(grouping: readings, by: \.source).max { $0.value.count < $1.value.count }?.key
        var result: [Date: SourcedValue] = [:]
        for (day, dayReadings) in Dictionary(grouping: readings, by: \.day) {
            let bySource = Dictionary(grouping: dayReadings, by: \.source)
            let chosen = overall.flatMap { bySource[$0] != nil ? $0 : nil }
                ?? bySource.max { $0.value.count < $1.value.count }?.key
            guard let chosen, let values = bySource[chosen], let mean = Stats.mean(values.map(\.value)) else { continue }
            result[day] = SourcedValue(value: mean, sourceID: chosen.id, sourceName: chosen.name)
        }
        return result
    }
}
