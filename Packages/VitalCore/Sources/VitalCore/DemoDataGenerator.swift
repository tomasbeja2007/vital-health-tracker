import Foundation

/// Deterministic, believable demo data for "Jordan" (born 1991, Apple Watch). Every day is generated lazily
/// from `(seed, dayIndex)`, so any day can be asked for in any order and always returns the same values.
///
/// Story: an improving trend over the whole period (HRV up, resting HR down, more steps, steadier bedtimes),
/// weekly rhythms (later weekend nights, workouts 3–4 times a week), a sick week ~6 weeks before the end
/// (low HRV, high resting HR, warmer wrist), and a ten-day holiday ~4 months before the end (late bedtimes).
public struct DemoDataGenerator: Sendable {
    public let seed: UInt64
    public let endDay: Date
    public let dayCount: Int
    public let calendar: Calendar
    /// First generated day (start of day).
    public let startDay: Date
    public var personName: String

    public static let sourceID = "demo.apple-watch"
    public static let sourceName = "Apple Watch"
    public static let birthYear = 1991

    public init(seed: UInt64 = 42, endDay: Date, dayCount: Int = 400, calendar: Calendar) {
        let end = calendar.startOfDay(for: endDay)
        let count = max(1, dayCount)
        self.seed = seed
        self.endDay = end
        self.dayCount = count
        self.calendar = calendar
        self.startDay = calendar.startOfDay(for: DayMath.adding(days: -(count - 1), to: end, calendar: calendar))
        self.personName = "Jordan"
    }

    /// Every generated day, oldest first.
    public var days: [Date] { DayMath.days(from: startDay, to: endDay, calendar: calendar) }

    public var profile: ProfileInputs { ProfileInputs(name: personName, birthYear: Self.birthYear) }

    // MARK: - Public data

    public func summary(for day: Date) -> DaySummary? {
        guard let index = self.index(of: day) else { return nil }
        let date = dayDate(index)
        let body = physiology(index)
        let workout = workoutPlan(index)
        let sick = sickness(index)
        let t = progress(index)
        var rng = generator(index, stream: 5)

        let baseSteps: Double = 7000 + 1600 * t
        let noise: Double = 1 + rng.gaussian(0, 0.15)
        var steps: Double = baseSteps * weekdayFactor(calendar.component(.weekday, from: date)) * noise
        if let workout {
            switch workout.kind {
            case .run: steps += Double(workout.minutes) * 160
            case .walk: steps += Double(workout.minutes) * 110
            default: break
            }
        }
        steps *= 1 - 0.55 * sick
        if isHoliday(index) { steps *= 1.25 }
        steps = Self.clamp(steps.rounded(), 1200, 35000)

        let workoutMinutes = Double(workout?.minutes ?? 0)
        let workoutEnergy = workout.map { Double($0.minutes) * $0.kcalPerMinute } ?? 0
        let energy = Self.clamp((250 + steps * 0.028 + workoutEnergy + rng.gaussian(0, 30)).rounded(), 120, 2500)
        let exercise = Self.clamp((workoutMinutes + steps / 600 + rng.gaussian(0, 4)).rounded(), 0, 240)
        var distance = steps * 0.76
        if let workout, let pace = workout.metersPerMinute { distance += pace * workoutMinutes }

        var vo2: Double?
        if let workout, workout.kind == .run || workout.kind == .walk || workout.kind == .cycle {
            vo2 = Self.round1(Self.clamp(43 + 3.2 * t + rng.gaussian(0, 0.25), 30, 60))
        }
        var weight: Double?
        if rng.chance(0.4) {
            weight = Self.round1(Self.clamp(73.6 - 2.2 * t + rng.gaussian(0, 0.25), 60, 90))
        }
        let maxHR = heartSamples(for: day).map { $0.bpm }.max()

        return DaySummary(day: date, steps: steps, activeEnergy: energy, exerciseMinutes: exercise, distanceMeters: distance.rounded(),
                          restingHeartRate: body.rhr,
                          hrv: SourcedValue(value: body.hrv, sourceID: Self.sourceID, sourceName: Self.sourceName),
                          respiratoryRate: body.resp, bloodOxygen: body.spo2, wristTemperature: body.temp,
                          vo2Max: vo2, weight: weight, maxHeartRate: maxHR, cycleDay: nil)
    }

    public func sleepSamples(forWakeDay day: Date) -> [SleepSample] {
        guard let index = self.index(of: day) else { return [] }
        let wakeDay = dayDate(index)
        let sick = sickness(index)
        let t = progress(index)
        var rng = generator(index, stream: 3)

        let weekday = calendar.component(.weekday, from: wakeDay)
        let weekendMorning = weekday == 7 || weekday == 1
        var bed = -55 + rng.gaussian(0, 26 - 14 * t)          // 23:05, steadier over time
        var wake = 420 + rng.gaussian(0, 12)                   // 07:00
        if weekendMorning {
            bed += 40 * (1 - 0.75 * t)
            wake += 65 * (1 - 0.5 * t)
        }
        if isHoliday(index) {
            bed += 95
            wake += 95
        }
        bed -= 40 * sick
        wake += 45 * sick
        if let workout = workoutPlan(index), Double(workout.startMinute) < wake + 20 {
            wake = Double(workout.startMinute) - 20
        }
        bed = Self.clamp(bed, -180, 120)
        wake = Self.clamp(wake, 330, 690)

        let bedDate = DayMath.date(on: wakeDay, minutesFromMidnight: Int(bed.rounded()), calendar: calendar)
        let wakeDate = DayMath.date(on: wakeDay, minutesFromMidnight: Int(wake.rounded()), calendar: calendar)
        guard wakeDate > bedDate else { return [] }

        var samples = [SleepSample(start: bedDate, end: wakeDate, stage: .inBed, sourceID: Self.sourceID, sourceName: Self.sourceName)]
        var cursor = bedDate
        func push(_ stage: SleepStage, _ minutes: Double) {
            guard cursor < wakeDate, minutes > 0 else { return }
            let end = min(cursor.addingTimeInterval(minutes * 60), wakeDate)
            samples.append(SleepSample(start: cursor, end: end, stage: stage, sourceID: Self.sourceID, sourceName: Self.sourceName))
            cursor = end
        }

        push(.awake, rng.range(5, 16) + 20 * sick)             // falling asleep
        var cycle = 0
        while cursor < wakeDate && cycle < 12 {
            let early = max(0, 1 - Double(cycle) * 0.28)
            let length = rng.range(84, 104)
            let deep = length * (0.07 + 0.19 * early) * (1 - 0.4 * sick)
            let rem = length * (0.17 + 0.13 * (1 - early))
            let core = max(10, length - deep - rem)
            push(.core, core * 0.45)
            push(.deep, deep)
            push(.core, core * 0.55)
            push(.rem, rem)
            if rng.chance(0.35 + 0.3 * sick) {
                let awake = rng.chance(0.3) ? rng.range(6, 14) : rng.range(1, 4)
                push(.awake, awake)
            }
            cycle += 1
        }
        push(.core, wakeDate.timeIntervalSince(cursor) / 60)
        return samples
    }

    public func heartSamples(for day: Date) -> [HeartSample] {
        guard let index = self.index(of: day) else { return [] }
        let date = dayDate(index)
        let body = physiology(index)
        let sick = sickness(index)
        let workout = workoutPlan(index)
        let window = workout.map { workoutInterval($0, on: date) }
        var rng = generator(index, stream: 4)
        var samples: [HeartSample] = []

        // Sparse daytime readings, 07:30–22:30, with a few brisk-walk moments.
        var minute = 450 + rng.range(0, 6)
        while minute < 1350 {
            var bpm = body.rhr + 10 + rng.gaussian(0, 4) + 6 * sick
            if rng.chance(0.035) { bpm = body.rhr + rng.range(62, 80) }
            let time = DayMath.date(on: date, minutesFromMidnight: Int(minute), calendar: calendar)
            let insideWorkout = window?.contains(time) ?? false
            if !insideWorkout {
                samples.append(HeartSample(date: time, bpm: Self.clamp(bpm.rounded(), 40, 190)))
            }
            minute += rng.range(4, 9)
        }

        // Dense workout readings every 10 s.
        if let workout, let window {
            let total = workout.minutes * 60
            var second = 0
            while second <= total {
                let ramp = min(1, min(Double(second) / 300, Double(total - second) / 240))
                var bpm = body.rhr + 25 + (workout.targetHR - body.rhr - 25) * ramp
                if workout.intervals {
                    bpm += ((second / 180) % 2 == 0 ? 12.0 : -10.0) * ramp
                }
                let wobble: Double = 4 * sin(Double(second) / 97)
                let drift: Double = 4 * Double(second) / Double(max(total, 1))
                bpm += wobble + drift + rng.gaussian(0, 2.5)
                samples.append(HeartSample(date: window.start.addingTimeInterval(Double(second)), bpm: Self.clamp(bpm.rounded(), 50, 192)))
                second += 10
            }
        }
        return samples.sorted { $0.date < $1.date }
    }

    public func workouts(for day: Date) -> [WorkoutSummary] {
        guard let index = self.index(of: day), let plan = workoutPlan(index) else { return [] }
        let interval = workoutInterval(plan, on: dayDate(index))
        let bpm = heartSamples(for: day).filter { interval.contains($0.date) }.map { $0.bpm }
        let distance = plan.metersPerMinute.map { ($0 * Double(plan.minutes)).rounded() }
        return [WorkoutSummary(id: "demo-\(seed)-\(index)", kind: plan.kind, start: interval.start, end: interval.end,
                               averageHeartRate: Stats.mean(bpm).map { $0.rounded() },
                               activeEnergy: (Double(plan.minutes) * plan.kcalPerMinute).rounded(),
                               distanceMeters: distance)]
    }

    // MARK: - Plan

    struct WorkoutPlan: Sendable {
        var kind: WorkoutKind
        var startMinute: Int
        var minutes: Int
        var targetHR: Double
        var kcalPerMinute: Double
        var metersPerMinute: Double?
        var intervals: Bool

        var isHard: Bool { targetHR >= 145 && minutes >= 25 }
    }

    struct Physiology: Sendable {
        var rhr: Double
        var hrv: Double
        var resp: Double
        var spo2: Double
        var temp: Double
    }

    func index(of date: Date) -> Int? {
        let day = calendar.startOfDay(for: date)
        guard let offset = calendar.dateComponents([.day], from: startDay, to: day).day,
              offset >= 0, offset < dayCount else { return nil }
        return offset
    }

    func dayDate(_ index: Int) -> Date {
        calendar.startOfDay(for: DayMath.adding(days: index, to: startDay, calendar: calendar))
    }

    func progress(_ index: Int) -> Double {
        dayCount > 1 ? Double(index) / Double(dayCount - 1) : 1
    }

    func generator(_ index: Int, stream: UInt64) -> SplitMix64 {
        let dayPart = UInt64(truncatingIfNeeded: index) &* 0x9E37_79B9_7F4A_7C15
        let streamPart = stream &* 0xD1B5_4A32_D192_ED03
        return SplitMix64(seed: SplitMix64.mix(seed ^ dayPart ^ streamPart))
    }

    /// 0 outside the sick week, up to 1 at its worst.
    func sickness(_ index: Int) -> Double {
        let profile: [Double] = [0.5, 1, 1, 0.9, 0.7, 0.5, 0.3]
        let offset = index - (dayCount - 47)
        guard offset >= 0, offset < profile.count else { return 0 }
        return profile[offset]
    }

    func isHoliday(_ index: Int) -> Bool {
        index >= dayCount - 130 && index < dayCount - 120
    }

    func weekdayFactor(_ weekday: Int) -> Double {
        switch weekday {
        case 1: 0.85
        case 7: 1.1
        default: 1.0
        }
    }

    func physiology(_ index: Int) -> Physiology {
        var rng = generator(index, stream: 2)
        let t = progress(index)
        let sick = sickness(index)
        let holiday = isHoliday(index)
        let hardYesterday = workoutPlan(index - 1)?.isHard ?? false
        let workoutLoad: Double = hardYesterday ? 1 : 0
        let holidayLoad: Double = holiday ? 1 : 0

        var rhr: Double = 58 - 5 * t
        rhr += rng.gaussian(0, 1.3)
        rhr += 7 * sick + 1.5 * workoutLoad + holidayLoad
        rhr = Self.clamp(rhr.rounded(), 42, 85)

        let hrvBase: Double = 46 + 10 * t
        var hrv: Double = hrvBase * (1 + rng.gaussian(0, 0.09))
        hrv -= 17 * sick + 4 * workoutLoad + 3 * holidayLoad
        hrv = Self.round1(Self.clamp(hrv, 18, 120))

        let resp = Self.round1(Self.clamp(14.6 + rng.gaussian(0, 0.25) + 1.6 * sick, 11, 21))
        let spo2 = Self.round1(Self.clamp(97 + rng.gaussian(0, 0.6) - 1.2 * sick, 92, 100))
        let temp = Self.round1(Self.clamp(35.2 + rng.gaussian(0, 0.12) + 0.7 * sick, 34, 37.5))
        return Physiology(rhr: rhr, hrv: hrv, resp: resp, spo2: spo2, temp: temp)
    }

    func workoutPlan(_ index: Int) -> WorkoutPlan? {
        guard index >= 0, index < dayCount, sickness(index) == 0 else { return nil }
        var rng = generator(index, stream: 1)
        let roll = rng.unit()
        let length = rng.unit()
        let jitter = Int(rng.gaussian(0, 8).rounded())
        if isHoliday(index) {
            guard roll < 0.7 else { return nil }
            return WorkoutPlan(kind: .walk, startMinute: 600 + jitter, minutes: 45 + Int(length * 40), targetHR: 104,
                               kcalPerMinute: 4.5, metersPerMinute: 85, intervals: false)
        }
        switch calendar.component(.weekday, from: dayDate(index)) {
        case 2:
            guard roll < 0.85 else { return nil }
            return WorkoutPlan(kind: .run, startMinute: 1090 + jitter, minutes: 40 + Int(length * 30), targetHR: 152,
                               kcalPerMinute: 11, metersPerMinute: 165, intervals: false)
        case 4:
            guard roll < 0.8 else { return nil }
            return WorkoutPlan(kind: .strength, startMinute: 1080 + jitter, minutes: 45 + Int(length * 15), targetHR: 118,
                               kcalPerMinute: 6, metersPerMinute: nil, intervals: false)
        case 5:
            guard roll < 0.35 else { return nil }
            return WorkoutPlan(kind: .hiit, startMinute: 450 + abs(jitter), minutes: 25 + Int(length * 10), targetHR: 158,
                               kcalPerMinute: 12, metersPerMinute: nil, intervals: true)
        case 6:
            guard roll < 0.7 else { return nil }
            return WorkoutPlan(kind: .run, startMinute: 1090 + jitter, minutes: 35 + Int(length * 25), targetHR: 150,
                               kcalPerMinute: 10.5, metersPerMinute: 160, intervals: false)
        case 7:
            guard roll < 0.75 else { return nil }
            return WorkoutPlan(kind: .cycle, startMinute: 570 + jitter, minutes: 75 + Int(length * 45), targetHR: 138,
                               kcalPerMinute: 9, metersPerMinute: 400, intervals: false)
        case 1:
            guard roll < 0.4 else { return nil }
            return WorkoutPlan(kind: .yoga, startMinute: 600 + jitter, minutes: 45, targetHR: 92,
                               kcalPerMinute: 3.5, metersPerMinute: nil, intervals: false)
        default:
            return nil
        }
    }

    func workoutInterval(_ plan: WorkoutPlan, on date: Date) -> DateInterval {
        let start = DayMath.date(on: date, minutesFromMidnight: plan.startMinute, calendar: calendar)
        return DateInterval(start: start, duration: Double(plan.minutes) * 60)
    }

    static func clamp(_ value: Double, _ lower: Double, _ upper: Double) -> Double {
        min(max(value, lower), upper)
    }

    static func round1(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }
}
