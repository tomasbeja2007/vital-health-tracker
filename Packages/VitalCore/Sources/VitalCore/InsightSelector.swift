import Foundation

/// Picks one insight per slot and day: deterministic (seeded by the calendar date and slot), skips templates
/// whose placeholders the context can't fill, never leaks a "{", and always returns something.
public enum InsightSelector {
    public static func pick(_ slot: InsightSlot, context: InsightContext, date: Date, calendar: Calendar) -> Insight {
        let values = placeholderValues(for: context)
        var candidates: [Candidate] = []
        for template in InsightLibrary.templates where template.slot == slot && template.condition.matches(context) {
            guard let headline = fill(template.headline, with: values),
                  let body = fill(template.body, with: values) else { continue }
            let weight = UInt64(1 + 2 * template.condition.specificity)
            candidates.append(Candidate(insight: Insight(id: template.id, headline: headline, body: body),
                                        priority: template.priority, weight: weight))
        }
        guard let topPriority = candidates.map({ $0.priority }).max() else { return fallback(slot) }
        let pool = candidates.filter { $0.priority == topPriority }
        let total = pool.reduce(UInt64(0)) { $0 + $1.weight }
        guard total > 0 else { return fallback(slot) }
        var ticket = seed(date: date, slot: slot, calendar: calendar) % total
        for candidate in pool {
            if ticket < candidate.weight { return candidate.insight }
            ticket -= candidate.weight
        }
        return pool[0].insight
    }

    struct Candidate {
        var insight: Insight
        var priority: Int
        var weight: UInt64
    }

    /// Guaranteed placeholder-free line for each slot.
    public static func fallback(_ slot: InsightSlot) -> Insight {
        let id = "fallback." + slot.rawValue
        switch slot {
        case .dailyHeadline, .recoveryDetail:
            return Insight(id: id, headline: "Today, measured against you.", body: "Every score here compares you with your own recent baseline.")
        case .sleepDetail:
            return Insight(id: id, headline: "Sleep, scored against your own nights.", body: "Duration, efficiency, timing and interruptions all feed the score.")
        case .effortDetail:
            return Insight(id: id, headline: "Effort follows the load on your heart.", body: "Higher heart-rate zones count for more.")
        case .trendsStory:
            return Insight(id: id, headline: "Your story, ninety days at a time.", body: "Trends look past single days to show where you're heading.")
        case .nightPending:
            return Insight(id: id, headline: "Your night is still being written.", body: "Scores arrive once last night's sleep syncs.")
        case .calibrating:
            return Insight(id: id, headline: "Getting to know you.", body: "Every night builds your baseline.")
        }
    }

    // MARK: - Placeholders

    /// Keys between braces in `text`.
    public static func placeholders(in text: String) -> Set<String> {
        var keys = Set<String>()
        var index = text.startIndex
        while let open = text[index...].firstIndex(of: "{") {
            let afterOpen = text.index(after: open)
            guard let close = text[afterOpen...].firstIndex(of: "}") else { break }
            keys.insert(String(text[afterOpen..<close]))
            index = text.index(after: close)
        }
        return keys
    }

    /// Replaces every `{key}`; nil when a key is missing or a brace would survive.
    static func fill(_ text: String, with values: [String: String]) -> String? {
        var result = ""
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            if character == "{" {
                let afterOpen = text.index(after: index)
                guard let close = text[afterOpen...].firstIndex(of: "}") else { return nil }
                guard let value = values[String(text[afterOpen..<close])] else { return nil }
                result += value
                index = text.index(after: close)
            } else {
                result.append(character)
                index = text.index(after: index)
            }
        }
        if result.contains("{") || result.contains("}") { return nil }
        return result
    }

    static func placeholderValues(for context: InsightContext) -> [String: String] {
        var values: [String: String] = [:]
        if let name = context.name?.trimmingCharacters(in: .whitespacesAndNewlines),
           let first = name.split(separator: " ").first {
            let clean = String(first).filter { $0 != "{" && $0 != "}" }
            if !clean.isEmpty { values["name"] = clean }
        }
        if let recovery = context.recovery { values["recovery"] = String(recovery) }
        if let sleep = context.sleep { values["sleep"] = String(sleep) }
        if let effort = context.effort { values["effort"] = String(effort) }
        if let range = context.suggestedEffort {
            values["rangeLow"] = String(range.lowerBound)
            values["rangeHigh"] = String(range.upperBound)
        }
        if let hrv = finite(context.hrv) { values["hrv"] = VitalFormat.number(hrv) }
        if let baseline = finite(context.hrvBaseline) { values["hrvBaseline"] = VitalFormat.number(baseline) }
        if let rhr = finite(context.rhr) { values["rhr"] = VitalFormat.number(rhr) }
        if let baseline = finite(context.rhrBaseline) { values["rhrBaseline"] = VitalFormat.number(baseline) }
        if let resp = finite(context.resp) { values["resp"] = VitalFormat.number(resp, digits: 1) }
        if let baseline = finite(context.respBaseline) { values["respBaseline"] = VitalFormat.number(baseline, digits: 1) }
        if let asleep = finite(context.asleepMinutes) { values["asleep"] = VitalFormat.duration(minutes: asleep) }
        if let need = finite(context.needMinutes) { values["need"] = VitalFormat.duration(minutes: need) }
        if let asleep = finite(context.asleepMinutes), let need = finite(context.needMinutes), need - asleep >= 1 {
            values["shortfall"] = VitalFormat.duration(minutes: need - asleep)
        }
        if let bedtime = context.bedtimeMinutes { values["bedtime"] = VitalFormat.clock(minutesSinceMidnight: bedtime) }
        if let streak = context.consistentBedtimeStreak, streak > 0 { values["streak"] = String(streak) }
        if let first = context.outsideMetrics.first {
            values["metric"] = metricName(first)
            values["Metric"] = capitalizedFirst(metricName(first))
        }
        if let days = context.outsideDays, days > 0 { values["outsideDays"] = String(days) }
        if let steps = finite(context.steps) { values["steps"] = VitalFormat.number(steps) }
        if let baseline = finite(context.stepsBaseline) { values["stepsBaseline"] = VitalFormat.number(baseline) }
        if let nights = context.nightsRemaining, nights > 0 {
            values["nightsLeft"] = nights == 1 ? "1 more night" : "\(nights) more nights"
        }
        if let vitality = context.vitality { values["vitality"] = String(vitality) }
        if let average = context.sleepAverage { values["sleepAverage"] = String(average) }
        if let average = context.recoveryAverage { values["recoveryAverage"] = String(average) }
        if let average = context.effortAverage { values["effortAverage"] = String(average) }
        return values
    }

    /// Mid-sentence display name of a metric.
    public static func metricName(_ metric: MetricKind) -> String {
        switch metric {
        case .recovery: "recovery"
        case .sleep: "sleep"
        case .effort: "effort"
        case .hrv: "HRV"
        case .restingHeartRate: "resting heart rate"
        case .respiratoryRate: "respiratory rate"
        case .bloodOxygen: "blood oxygen"
        case .wristTemperature: "wrist temperature"
        case .steps: "steps"
        case .activeEnergy: "active energy"
        case .exerciseMinutes: "exercise minutes"
        case .vo2Max: "VO₂ max"
        case .weight: "weight"
        case .cycleDay: "cycle day"
        }
    }

    static func capitalizedFirst(_ text: String) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased() + text.dropFirst()
    }

    static func finite(_ value: Double?) -> Double? {
        guard let value, value.isFinite else { return nil }
        return value
    }

    /// Stable across launches and platforms (never `hashValue`).
    static func seed(date: Date, slot: InsightSlot, calendar: Calendar) -> UInt64 {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let ymd = (components.year ?? 0) * 10_000 + (components.month ?? 0) * 100 + (components.day ?? 0)
        var value = UInt64(truncatingIfNeeded: ymd)
        for scalar in slot.rawValue.unicodeScalars {
            value = value &* 31 &+ UInt64(scalar.value)
        }
        return SplitMix64.mix(value)
    }
}
