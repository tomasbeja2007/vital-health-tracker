import Foundation
import HealthKit
import VitalCore

/// The one shared `HKHealthStore` (CLAUDE.md: one shared store).
nonisolated enum SharedHealthStore {
    nonisolated(unsafe) static let store = HKHealthStore()
}

/// Read types, units and HealthKit → VitalCore mapping. Pure, nonisolated.
nonisolated enum HealthKitTypes {
    /// Exactly the read set from the brief §4. The app never writes.
    static var read: Set<HKObjectType> {
        let quantities: [HKQuantityTypeIdentifier] = [
            .stepCount, .activeEnergyBurned, .appleExerciseTime, .distanceWalkingRunning,
            .heartRate, .restingHeartRate, .walkingHeartRateAverage, .heartRateVariabilitySDNN,
            .respiratoryRate, .oxygenSaturation, .appleSleepingWristTemperature,
            .vo2Max, .bodyMass,
        ]
        var set = Set<HKObjectType>(quantities.map { HKQuantityType($0) as HKObjectType })
        set.insert(HKCategoryType(.sleepAnalysis))
        set.insert(HKCategoryType(.menstrualFlow))
        set.insert(HKObjectType.workoutType())
        set.insert(HKCharacteristicType(.dateOfBirth))
        return set
    }

    /// Types registered for hourly background delivery.
    static var backgroundTypes: [HKSampleType] {
        [HKCategoryType(.sleepAnalysis), HKQuantityType(.heartRateVariabilitySDNN), HKQuantityType(.restingHeartRate)]
    }

    static var bpm: HKUnit { HKUnit.count().unitDivided(by: .minute()) }
    static var milliseconds: HKUnit { HKUnit.secondUnit(with: .milli) }
    static var vo2: HKUnit { HKUnit.literUnit(with: .milli).unitDivided(by: HKUnit.gramUnit(with: .kilo).unitMultiplied(by: .minute())) }

    /// The sample type that feeds a metric (used for source lookup).
    static func sampleType(for metric: MetricKind) -> HKSampleType {
        switch metric {
        case .hrv, .recovery: return HKQuantityType(.heartRateVariabilitySDNN)
        case .restingHeartRate: return HKQuantityType(.restingHeartRate)
        case .respiratoryRate: return HKQuantityType(.respiratoryRate)
        case .bloodOxygen: return HKQuantityType(.oxygenSaturation)
        case .wristTemperature: return HKQuantityType(.appleSleepingWristTemperature)
        case .steps: return HKQuantityType(.stepCount)
        case .activeEnergy: return HKQuantityType(.activeEnergyBurned)
        case .exerciseMinutes: return HKQuantityType(.appleExerciseTime)
        case .vo2Max: return HKQuantityType(.vo2Max)
        case .weight: return HKQuantityType(.bodyMass)
        case .effort: return HKQuantityType(.heartRate)
        case .sleep: return HKCategoryType(.sleepAnalysis)
        case .cycleDay: return HKCategoryType(.menstrualFlow)
        }
    }

    static func stage(for value: Int) -> SleepStage? {
        guard let analysis = HKCategoryValueSleepAnalysis(rawValue: value) else { return nil }
        switch analysis {
        case .inBed: return .inBed
        case .awake: return .awake
        case .asleepUnspecified: return .asleepUnspecified
        case .asleepCore: return .core
        case .asleepDeep: return .deep
        case .asleepREM: return .rem
        @unknown default: return nil
        }
    }

    static func workoutKind(_ type: HKWorkoutActivityType) -> WorkoutKind {
        switch type {
        case .running: .run
        case .walking, .hiking: .walk
        case .cycling, .handCycling: .cycle
        case .swimming: .swim
        case .traditionalStrengthTraining, .functionalStrengthTraining, .coreTraining: .strength
        case .yoga, .pilates, .mindAndBody: .yoga
        case .highIntensityIntervalTraining, .crossTraining, .mixedCardio: .hiit
        default: .other
        }
    }

    static func samplePredicate(from start: Date, to end: Date) -> NSPredicate {
        HKQuery.predicateForSamples(withStart: start, end: end, options: [])
    }

    /// Maps HealthKit's locked-database error to `.locked`; rethrows anything else.
    static func mapped(_ error: any Error) -> any Error {
        if let hkError = error as? HKError, hkError.code == .errorDatabaseInaccessible {
            return HealthDataError.locked
        }
        return error
    }
}
