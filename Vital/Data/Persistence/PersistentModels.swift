import Foundation
import SwiftData

/// What the user told us (mirror of `AppSettings.profile` + onboarding picks). Local only.
@Model
final class UserProfile {
    var name: String = ""
    var birthYear: Int? = nil
    var sleepNeedOverride: Double? = nil
    var preferredSleepSourceID: String? = nil
    var goals: [String] = []
    var wearable: String? = nil
    var updatedAt: Date = Date.distantPast

    init() {}
}

/// A cached day of scores. Cache only — always recomputable; `inputHash` invalidates it.
@Model
final class DailyScoreCache {
    @Attribute(.unique) var day: Date = Date.distantPast
    var sleep: Int? = nil
    var recovery: Int? = nil
    var effort: Int? = nil
    var inputHash: String = ""
    var computedAt: Date = Date.distantPast

    init(day: Date, sleep: Int?, recovery: Int?, effort: Int?, inputHash: String, computedAt: Date) {
        self.day = day
        self.sleep = sleep
        self.recovery = recovery
        self.effort = effort
        self.inputHash = inputHash
        self.computedAt = computedAt
    }
}

/// A milestone stone the user has earned (`MilestoneKind.rawValue`) and the day it was achieved.
@Model
final class UnlockedMilestone {
    @Attribute(.unique) var kind: String = ""
    var date: Date = Date.distantPast

    init(kind: String, date: Date) {
        self.kind = kind
        self.date = date
    }
}
