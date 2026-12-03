import Foundation
import VitalCore

extension HealthRepository {
    /// Every milestone with its unlock date and live progress. Persists new unlocks (not in demo mode).
    func milestones() async -> [MilestoneState] {
        await loadIfNeeded()
        let last = today
        await ensureScores(from: DayMath.adding(days: -29, to: last, calendar: calendar), through: last)
        let unlocked = evaluateMilestones()
        let recovery = recoveryScoresByDay()
        return MilestoneKind.allCases.map { kind in
            MilestoneState(kind: kind, unlockedOn: unlocked[kind],
                           progress: MilestoneEvaluator.progress(kind, nights: history.nights, days: history.days,
                                                                 recoveryScores: recovery, calendar: calendar))
        }
    }

    /// Runs the evaluator against cached history; returns every unlocked milestone (old + new).
    @discardableResult
    func evaluateMilestones() -> [MilestoneKind: Date] {
        var unlocked = isDemoMode ? demoUnlocked : persistence.unlockedMilestones()
        let fresh = MilestoneEvaluator.evaluate(nights: history.nights, days: history.days,
                                                recoveryScores: recoveryScoresByDay(),
                                                alreadyUnlocked: Set(unlocked.keys), calendar: calendar)
        guard !fresh.isEmpty else { return unlocked }
        for (kind, date) in fresh.sorted(by: { $0.value < $1.value }) {
            unlocked[kind] = date
            if isDemoMode { demoUnlocked[kind] = date } else { persistence.unlock(kind, on: date) }
            if !newlyUnlocked.contains(kind) { newlyUnlocked.append(kind) }
        }
        persistence.save()
        return unlocked
    }

    #if DEBUG
    /// Developer section: unlock every stone today.
    func unlockAllMilestones() {
        let date = today
        for kind in MilestoneKind.allCases {
            if isDemoMode { demoUnlocked[kind] = date } else { persistence.unlock(kind, on: date) }
        }
        persistence.save()
        lastUpdated = Date.now
    }
    #endif

    func recoveryScoresByDay() -> [Date: Int] {
        var result: [Date: Int] = [:]
        for (day, value) in scores {
            if let recovery = value.recovery { result[day] = recovery }
        }
        return result
    }
}
