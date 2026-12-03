import Foundation
import SwiftData
import VitalCore

/// Main-actor access to the SwiftData cache (scores, unlocked milestones, profile mirror).
final class PersistenceStore {
    let container: ModelContainer
    private var scoreRows: [Date: DailyScoreCache]?

    init(container: ModelContainer) {
        self.container = container
    }

    private var context: ModelContext { container.mainContext }

    // MARK: Scores

    func cachedScores(for day: Date, hash: String) -> DailyScores? {
        guard let row = rows()[day], row.inputHash == hash else { return nil }
        return DailyScores(day: day, sleep: row.sleep, recovery: row.recovery, effort: row.effort)
    }

    func store(_ scores: DailyScores, hash: String) {
        var rows = rows()
        if let row = rows[scores.day] {
            row.sleep = scores.sleep
            row.recovery = scores.recovery
            row.effort = scores.effort
            row.inputHash = hash
            row.computedAt = .now
        } else {
            let row = DailyScoreCache(day: scores.day, sleep: scores.sleep, recovery: scores.recovery,
                                      effort: scores.effort, inputHash: hash, computedAt: .now)
            context.insert(row)
            rows[scores.day] = row
            scoreRows = rows
        }
    }

    func clearScores() {
        try? context.delete(model: DailyScoreCache.self)
        scoreRows = [:]
        save()
    }

    private func rows() -> [Date: DailyScoreCache] {
        if let scoreRows { return scoreRows }
        let fetched = (try? context.fetch(FetchDescriptor<DailyScoreCache>())) ?? []
        let map = Dictionary(fetched.map { ($0.day, $0) }, uniquingKeysWith: { a, _ in a })
        scoreRows = map
        return map
    }

    // MARK: Milestones

    func unlockedMilestones() -> [MilestoneKind: Date] {
        let rows = (try? context.fetch(FetchDescriptor<UnlockedMilestone>())) ?? []
        var result: [MilestoneKind: Date] = [:]
        for row in rows {
            if let kind = MilestoneKind(rawValue: row.kind) { result[kind] = row.date }
        }
        return result
    }

    func unlock(_ kind: MilestoneKind, on date: Date) {
        context.insert(UnlockedMilestone(kind: kind.rawValue, date: date))
    }

    // MARK: Profile mirror

    func syncProfile(_ profile: ProfileInputs, goals: [String], wearable: String?) {
        let existing = (try? context.fetch(FetchDescriptor<UserProfile>()))?.first
        let row = existing ?? UserProfile()
        if existing == nil { context.insert(row) }
        row.name = profile.name
        row.birthYear = profile.birthYear
        row.sleepNeedOverride = profile.sleepNeedOverride
        row.preferredSleepSourceID = profile.preferredSleepSourceID
        row.goals = goals
        row.wearable = wearable
        row.updatedAt = .now
        save()
    }

    func save() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
