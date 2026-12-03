import Foundation

/// Turns raw, possibly overlapping multi-source sleep samples into one `NightSleep` per wake day.
///
/// Rules:
/// - Samples of one source closer than 2 h are one session.
/// - A session under 3 h that starts between 10:00 and 18:00 is a nap and never the main night.
/// - A session belongs to the wake day whose night window (18:00 previous day → 14:00) holds its midpoint,
///   so a night that starts after midnight still belongs to that morning.
/// - One source per night: the preferred source → a source with stage data → the most asleep minutes.
///   Sources are never added together.
/// - Overlapping samples inside one source are resolved by stage specificity
///   (deep > REM > core > awake > asleepUnspecified > in bed).
public enum SleepAssembler {
    static let sessionGap: TimeInterval = 2 * 3600
    static let napMaximum: TimeInterval = 3 * 3600

    public static func night(forWakeDay day: Date, samples: [SleepSample], preferredSourceID: String?, calendar: Calendar) -> NightSleep? {
        let wake = calendar.startOfDay(for: day)
        let window = DayMath.nightWindow(forWakeDay: wake, calendar: calendar)
        let lower = calendar.date(byAdding: .hour, value: -18, to: window.start) ?? window.start
        let upper = calendar.date(byAdding: .hour, value: 18, to: window.end) ?? window.end
        let relevant = samples.filter { $0.end > lower && $0.start < upper }
        let candidates = candidatesByDay(sessions(from: relevant), calendar: calendar)[wake] ?? []
        return choose(candidates, preferredSourceID: preferredSourceID)
    }

    public static func nights(from samples: [SleepSample], preferredSourceID: String?, calendar: Calendar) -> [NightSleep] {
        let byDay = candidatesByDay(sessions(from: samples), calendar: calendar)
        return byDay.keys.sorted().compactMap { choose(byDay[$0] ?? [], preferredSourceID: preferredSourceID) }
    }

    // MARK: - Sessions

    struct Session: Sendable {
        var sourceID: String
        var sourceName: String
        var samples: [SleepSample]
        var start: Date
        var end: Date

        var duration: TimeInterval { end.timeIntervalSince(start) }
        var midpoint: Date { start.addingTimeInterval(duration / 2) }
    }

    static func sessions(from samples: [SleepSample]) -> [Session] {
        let valid = samples.filter { $0.end > $0.start }
        let bySource = Dictionary(grouping: valid, by: { $0.sourceID })
        var result: [Session] = []
        for sourceID in bySource.keys.sorted() {
            let sorted = (bySource[sourceID] ?? []).sorted { lhs, rhs in
                lhs.start == rhs.start ? lhs.end < rhs.end : lhs.start < rhs.start
            }
            var current: Session?
            for sample in sorted {
                if var session = current, sample.start.timeIntervalSince(session.end) <= sessionGap {
                    session.samples.append(sample)
                    session.end = max(session.end, sample.end)
                    current = session
                } else {
                    if let session = current { result.append(session) }
                    current = Session(sourceID: sample.sourceID, sourceName: sample.sourceName, samples: [sample], start: sample.start, end: sample.end)
                }
            }
            if let session = current { result.append(session) }
        }
        return result
    }

    static func isNap(_ session: Session, calendar: Calendar) -> Bool {
        let startMinute = DayMath.minutesSinceMidnight(session.start, calendar: calendar)
        return session.duration < napMaximum && startMinute >= 600 && startMinute < 1080
    }

    /// The wake day whose night window contains the session midpoint; nil for a midpoint between 14:00 and 18:00.
    static func wakeDay(for session: Session, calendar: Calendar) -> Date? {
        let mid = session.midpoint
        let day = calendar.startOfDay(for: mid)
        let evening = DayMath.date(on: day, hour: 18, minute: 0, calendar: calendar)
        let afternoon = DayMath.date(on: day, hour: 14, minute: 0, calendar: calendar)
        if mid >= evening { return calendar.startOfDay(for: DayMath.adding(days: 1, to: day, calendar: calendar)) }
        if mid < afternoon { return day }
        return nil
    }

    /// Main (non-nap) night per wake day and source.
    static func candidatesByDay(_ sessions: [Session], calendar: Calendar) -> [Date: [NightSleep]] {
        var mains: [Date: [String: NightSleep]] = [:]
        for session in sessions where !isNap(session, calendar: calendar) {
            guard let day = wakeDay(for: session, calendar: calendar),
                  let night = makeNight(session, wakeDay: day) else { continue }
            if let existing = mains[day]?[session.sourceID], existing.asleepMinutes >= night.asleepMinutes { continue }
            mains[day, default: [:]][session.sourceID] = night
        }
        return mains.mapValues { Array($0.values) }
    }

    static func makeNight(_ session: Session, wakeDay: Date) -> NightSleep? {
        let segments = resolve(session.samples)
        guard let first = segments.first, let last = segments.last else { return nil }
        return NightSleep(wakeDay: wakeDay, sourceID: session.sourceID, sourceName: session.sourceName,
                          bedtime: first.start, wakeTime: last.end, segments: segments)
    }

    static func choose(_ candidates: [NightSleep], preferredSourceID: String?) -> NightSleep? {
        if let preferred = preferredSourceID, let night = candidates.first(where: { $0.sourceID == preferred }) {
            return night
        }
        let staged = candidates.filter { $0.hasStages }
        let pool = staged.isEmpty ? candidates : staged
        return pool.max { a, b in
            if a.asleepMinutes != b.asleepMinutes { return a.asleepMinutes < b.asleepMinutes }
            return a.sourceID > b.sourceID
        }
    }

    // MARK: - Overlap resolution inside one source

    static func priority(_ stage: SleepStage) -> Int {
        switch stage {
        case .deep: 6
        case .rem: 5
        case .core: 4
        case .awake: 3
        case .asleepUnspecified: 2
        case .inBed: 1
        }
    }

    /// Splits the samples at every boundary and keeps the most specific stage for each slice.
    static func resolve(_ samples: [SleepSample]) -> [SleepStageSegment] {
        var boundaries = Set<Date>()
        for sample in samples where sample.end > sample.start {
            boundaries.insert(sample.start)
            boundaries.insert(sample.end)
        }
        let edges = boundaries.sorted()
        guard edges.count >= 2 else { return [] }
        var segments: [SleepStageSegment] = []
        for index in 0..<(edges.count - 1) {
            let sliceStart = edges[index]
            let sliceEnd = edges[index + 1]
            var best: SleepStage?
            for sample in samples where sample.start <= sliceStart && sample.end >= sliceEnd {
                if let current = best, priority(current) >= priority(sample.stage) { continue }
                best = sample.stage
            }
            guard let stage = best else { continue }
            if let last = segments.last, last.stage == stage, last.end == sliceStart {
                segments[segments.count - 1].end = sliceEnd
            } else {
                segments.append(SleepStageSegment(start: sliceStart, end: sliceEnd, stage: stage))
            }
        }
        return segments
    }
}
