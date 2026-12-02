import Foundation

// MARK: - Bands

/// Recovery band. Thriving 67–100, Steady 34–66, Low 0–33.
public enum Band: String, Sendable, Codable, CaseIterable, Hashable {
    case thriving, steady, low

    public init(score: Int) {
        switch score {
        case 67...: self = .thriving
        case 34...66: self = .steady
        default: self = .low
        }
    }
}

/// Generic quality band used for Sleep and area scores (same thresholds as Recovery).
public typealias QualityBand = Band

// MARK: - Metrics

public enum MetricKind: String, Sendable, Codable, CaseIterable, Hashable {
    case recovery, sleep, effort
    case hrv, restingHeartRate, respiratoryRate, bloodOxygen, wristTemperature
    case steps, activeEnergy, exerciseMinutes, vo2Max, weight, cycleDay

    /// The five vitals checked by the Health Monitor, in display order.
    public static let monitored: [MetricKind] = [.hrv, .restingHeartRate, .respiratoryRate, .bloodOxygen, .wristTemperature]
}

// MARK: - Sleep

public enum SleepStage: String, Sendable, Codable, CaseIterable, Hashable {
    case inBed, awake, asleepUnspecified, core, deep, rem

    public var isAsleep: Bool {
        switch self {
        case .asleepUnspecified, .core, .deep, .rem: true
        case .inBed, .awake: false
        }
    }

    /// True for the stage values only wearables with staging write.
    public var isStaged: Bool {
        switch self {
        case .core, .deep, .rem: true
        case .inBed, .awake, .asleepUnspecified: false
        }
    }
}

/// One raw sleep-analysis sample, already mapped out of HealthKit.
public struct SleepSample: Sendable, Codable, Hashable {
    public var start: Date
    public var end: Date
    public var stage: SleepStage
    public var sourceID: String
    public var sourceName: String

    public init(start: Date, end: Date, stage: SleepStage, sourceID: String, sourceName: String) {
        self.start = start
        self.end = end
        self.stage = stage
        self.sourceID = sourceID
        self.sourceName = sourceName
    }

    public var duration: TimeInterval { max(0, end.timeIntervalSince(start)) }
}

/// A resolved, non-overlapping stage segment of one night.
public struct SleepStageSegment: Sendable, Codable, Hashable {
    public var start: Date
    public var end: Date
    public var stage: SleepStage

    public init(start: Date, end: Date, stage: SleepStage) {
        self.start = start
        self.end = end
        self.stage = stage
    }

    public var minutes: Double { max(0, end.timeIntervalSince(start)) / 60 }
}

/// One night of sleep from a single source, assigned to the date the user woke up.
public struct NightSleep: Sendable, Codable, Hashable {
    /// Local start of the wake day.
    public var wakeDay: Date
    public var sourceID: String
    public var sourceName: String
    public var bedtime: Date
    public var wakeTime: Date
    public var segments: [SleepStageSegment]

    public init(wakeDay: Date, sourceID: String, sourceName: String, bedtime: Date, wakeTime: Date, segments: [SleepStageSegment]) {
        self.wakeDay = wakeDay
        self.sourceID = sourceID
        self.sourceName = sourceName
        self.bedtime = bedtime
        self.wakeTime = wakeTime
        self.segments = segments
    }

    public var inBedMinutes: Double { max(0, wakeTime.timeIntervalSince(bedtime)) / 60 }
    public var asleepMinutes: Double { segments.filter { $0.stage.isAsleep }.reduce(0) { $0 + $1.minutes } }
    public var hasStages: Bool { segments.contains { $0.stage.isStaged } }

    public func minutes(in stage: SleepStage) -> Double {
        segments.filter { $0.stage == stage }.reduce(0) { $0 + $1.minutes }
    }

    public var awakeMinutes: Double { minutes(in: .awake) }
    public var restorativeMinutes: Double { minutes(in: .deep) + minutes(in: .rem) }

    /// Asleep ÷ in bed, 0…1. Zero when there is no time in bed.
    public var efficiency: Double {
        inBedMinutes > 0 ? min(1, asleepMinutes / inBedMinutes) : 0
    }

    /// Awake segments longer than 5 minutes that fall between two asleep segments.
    public var interruptions: Int {
        guard let firstAsleep = segments.firstIndex(where: { $0.stage.isAsleep }),
              let lastAsleep = segments.lastIndex(where: { $0.stage.isAsleep }),
              firstAsleep < lastAsleep else { return 0 }
        return segments[firstAsleep...lastAsleep].filter { $0.stage == .awake && $0.minutes > 5 }.count
    }
}

// MARK: - Heart and activity

public struct HeartSample: Sendable, Codable, Hashable {
    public var date: Date
    public var bpm: Double

    public init(date: Date, bpm: Double) {
        self.date = date
        self.bpm = bpm
    }
}

/// A value tagged with the source that wrote it (HRV is only compared within one source).
public struct SourcedValue: Sendable, Codable, Hashable {
    public var value: Double
    public var sourceID: String
    public var sourceName: String

    public init(value: Double, sourceID: String, sourceName: String) {
        self.value = value
        self.sourceID = sourceID
        self.sourceName = sourceName
    }
}

public enum WorkoutKind: String, Sendable, Codable, CaseIterable, Hashable {
    case run, walk, cycle, swim, strength, yoga, hiit, other
}

public struct WorkoutSummary: Sendable, Codable, Hashable, Identifiable {
    public var id: String
    public var kind: WorkoutKind
    public var start: Date
    public var end: Date
    public var averageHeartRate: Double?
    public var activeEnergy: Double?
    public var distanceMeters: Double?

    public init(id: String, kind: WorkoutKind, start: Date, end: Date, averageHeartRate: Double? = nil, activeEnergy: Double? = nil, distanceMeters: Double? = nil) {
        self.id = id
        self.kind = kind
        self.start = start
        self.end = end
        self.averageHeartRate = averageHeartRate
        self.activeEnergy = activeEnergy
        self.distanceMeters = distanceMeters
    }

    public var minutes: Double { max(0, end.timeIntervalSince(start)) / 60 }
}

/// Everything known about one calendar day (local midnight to midnight), already summarised.
/// Sums come from HealthKit statistics collections, never from raw samples.
public struct DaySummary: Sendable, Codable, Hashable {
    public var day: Date
    public var steps: Double?
    public var activeEnergy: Double?
    public var exerciseMinutes: Double?
    public var distanceMeters: Double?
    public var restingHeartRate: Double?
    public var hrv: SourcedValue?
    public var respiratoryRate: Double?
    public var bloodOxygen: Double?
    /// Absolute sleeping wrist temperature in °C.
    public var wristTemperature: Double?
    public var vo2Max: Double?
    public var weight: Double?
    public var maxHeartRate: Double?
    public var cycleDay: Int?

    public init(day: Date, steps: Double? = nil, activeEnergy: Double? = nil, exerciseMinutes: Double? = nil, distanceMeters: Double? = nil,
                restingHeartRate: Double? = nil, hrv: SourcedValue? = nil, respiratoryRate: Double? = nil, bloodOxygen: Double? = nil,
                wristTemperature: Double? = nil, vo2Max: Double? = nil, weight: Double? = nil, maxHeartRate: Double? = nil, cycleDay: Int? = nil) {
        self.day = day
        self.steps = steps
        self.activeEnergy = activeEnergy
        self.exerciseMinutes = exerciseMinutes
        self.distanceMeters = distanceMeters
        self.restingHeartRate = restingHeartRate
        self.hrv = hrv
        self.respiratoryRate = respiratoryRate
        self.bloodOxygen = bloodOxygen
        self.wristTemperature = wristTemperature
        self.vo2Max = vo2Max
        self.weight = weight
        self.maxHeartRate = maxHeartRate
        self.cycleDay = cycleDay
    }

    public func value(of kind: MetricKind) -> Double? {
        switch kind {
        case .steps: steps
        case .activeEnergy: activeEnergy
        case .exerciseMinutes: exerciseMinutes
        case .restingHeartRate: restingHeartRate
        case .hrv: hrv?.value
        case .respiratoryRate: respiratoryRate
        case .bloodOxygen: bloodOxygen
        case .wristTemperature: wristTemperature
        case .vo2Max: vo2Max
        case .weight: weight
        case .cycleDay: cycleDay.map { Double($0) }
        case .recovery, .sleep, .effort: nil
        }
    }
}

/// What the user told us in onboarding / settings that affects the maths.
public struct ProfileInputs: Sendable, Codable, Hashable {
    public var name: String
    public var birthYear: Int?
    /// Manual sleep need in minutes (7h–10h); nil = Auto.
    public var sleepNeedOverride: Double?
    public var preferredSleepSourceID: String?

    public init(name: String = "", birthYear: Int? = nil, sleepNeedOverride: Double? = nil, preferredSleepSourceID: String? = nil) {
        self.name = name
        self.birthYear = birthYear
        self.sleepNeedOverride = sleepNeedOverride
        self.preferredSleepSourceID = preferredSleepSourceID
    }

    public func age(on date: Date, calendar: Calendar) -> Int? {
        guard let birthYear else { return nil }
        let year = calendar.component(.year, from: date)
        let age = year - birthYear
        return (10...110).contains(age) ? age : nil
    }
}
