import Foundation
import HealthKit
import VitalCore

/// Reads Apple Health through the async query descriptors and maps every result into VitalCore
/// value types before it leaves this type. Read-only: never requests share (write) access.
nonisolated final class HealthKitDataSource: HealthDataSource, @unchecked Sendable {
    let store: HKHealthStore

    init(store: HKHealthStore = SharedHealthStore.store) {
        self.store = store
    }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    var isDemo: Bool { false }

    var calendar: Calendar { Calendar.current }

    func requestAuthorization() async throws {
        guard isAvailable else { throw HealthDataError.unavailable }
        try await store.requestAuthorization(toShare: [], read: HealthKitTypes.read)
    }

    func shouldRequestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        do {
            let status = try await store.statusForAuthorizationRequest(toShare: [], read: HealthKitTypes.read)
            return status == .shouldRequest
        } catch {
            return true
        }
    }

    func birthYear() -> Int? {
        (try? store.dateOfBirthComponents())?.year
    }

    func sourceNames(for metric: MetricKind) async -> [HealthSource] {
        guard isAvailable else { return [] }
        let type = HealthKitTypes.sampleType(for: metric)
        return await withCheckedContinuation { continuation in
            let query = HKSourceQuery(sampleType: type, samplePredicate: nil) { _, sources, _ in
                let mapped = (sources ?? []).map { HealthSource(id: $0.bundleIdentifier, name: $0.name) }
                continuation.resume(returning: mapped.sorted { $0.name < $1.name })
            }
            store.execute(query)
        }
    }

    // MARK: Samples

    func sleepSamples(from start: Date, to end: Date) async throws -> [SleepSample] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.sleepAnalysis),
                                         predicate: HealthKitTypes.samplePredicate(from: start, to: end))],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        do {
            let samples = try await descriptor.result(for: store)
            return samples.compactMap { sample in
                guard let stage = HealthKitTypes.stage(for: sample.value) else { return nil }
                let source = sample.sourceRevision.source
                return SleepSample(start: sample.startDate, end: sample.endDate, stage: stage,
                                   sourceID: source.bundleIdentifier, sourceName: source.name)
            }
        } catch {
            throw HealthKitTypes.mapped(error)
        }
    }

    func heartSamples(from start: Date, to end: Date) async throws -> [HeartSample] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: HKQuantityType(.heartRate),
                                         predicate: HealthKitTypes.samplePredicate(from: start, to: end))],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        do {
            let unit = HealthKitTypes.bpm
            let samples = try await descriptor.result(for: store)
            return samples.map { HeartSample(date: $0.startDate, bpm: $0.quantity.doubleValue(for: unit)) }
        } catch {
            throw HealthKitTypes.mapped(error)
        }
    }

    func workouts(from start: Date, to end: Date) async throws -> [WorkoutSummary] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.workout(HealthKitTypes.samplePredicate(from: start, to: end))],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        do {
            let workouts = try await descriptor.result(for: store)
            return workouts.map(Self.summary)
        } catch {
            throw HealthKitTypes.mapped(error)
        }
    }

    private static func summary(_ workout: HKWorkout) -> WorkoutSummary {
        let heart = workout.statistics(for: HKQuantityType(.heartRate))?.averageQuantity()
        let energy = workout.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()
        let distance = workout.statistics(for: HKQuantityType(.distanceWalkingRunning))?.sumQuantity()
        return WorkoutSummary(
            id: workout.uuid.uuidString,
            kind: HealthKitTypes.workoutKind(workout.workoutActivityType),
            start: workout.startDate,
            end: workout.endDate,
            averageHeartRate: heart?.doubleValue(for: HealthKitTypes.bpm),
            activeEnergy: energy?.doubleValue(for: .kilocalorie()),
            distanceMeters: distance?.doubleValue(for: .meter())
        )
    }
}
