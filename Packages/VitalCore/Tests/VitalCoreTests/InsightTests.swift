import XCTest
@testable import VitalCore

final class InsightTests: XCTestCase {
    let calendar = TestCalendars.newYork

    let full = InsightContext(name: "Jordan Lee", recovery: 78, recoveryBand: .thriving, sleep: 84, sleepBand: .thriving,
                              effort: 62, suggestedEffort: 60...85, hrv: 62, hrvBaseline: 54, rhr: 52, rhrBaseline: 55,
                              resp: 14.6, respBaseline: 14.5, asleepMinutes: 400, needMinutes: 485, bedtimeMinutes: 1360,
                              consistentBedtimeStreak: 7, outsideMetrics: [.restingHeartRate], outsideDays: 3,
                              trendDirection: .up, sleepTrend: .up, rhrTrend: .down, steps: 12_486, stepsBaseline: 8_410,
                              nightsRemaining: 2, vitality: 81, sleepAverage: 79, recoveryAverage: 61, effortAverage: 54)

    var contexts: [InsightContext] {
        var calm = full
        calm.outsideMetrics = []
        calm.outsideDays = nil
        let low = InsightContext(recovery: 22, recoveryBand: .low, sleep: 41, sleepBand: .low, effort: 70, suggestedEffort: 15...40,
                                 rhr: 63, rhrBaseline: 55, outsideMetrics: [.hrv, .wristTemperature], outsideDays: 1, trendDirection: .down)
        let calibrating = InsightContext(name: "  ", nightsRemaining: 1)
        let braces = InsightContext(name: "{name}", recovery: 50, recoveryBand: .steady)
        return [InsightContext(), full, calm, low, calibrating, braces]
    }

    func testLibraryHasSixtyUniqueTemplatesCoveringEverySlot() {
        let templates = InsightLibrary.templates
        XCTAssertGreaterThanOrEqual(templates.count, 60)
        XCTAssertEqual(Set(templates.map { $0.id }).count, templates.count, "ids are unique")
        for slot in InsightSlot.allCases {
            let inSlot = templates.filter { $0.slot == slot }
            XCTAssertGreaterThanOrEqual(inSlot.count, 3, "\(slot)")
            XCTAssertTrue(inSlot.contains { $0.placeholders.isEmpty && $0.condition.specificity == 0 }, "\(slot) has an unconditional plain line")
        }
    }

    func testVoiceRules() {
        for template in InsightLibrary.templates {
            for text in [template.headline, template.body] {
                let lower = text.lowercased()
                XCTAssertFalse(text.contains("!"), template.id)
                XCTAssertFalse(lower.contains("you should"), template.id)
                XCTAssertFalse(lower.contains("strain"), template.id)
                XCTAssertFalse(lower.contains("readiness"), template.id)
                XCTAssertFalse(lower.contains("whoop"), template.id)
                XCTAssertFalse(text.isEmpty, template.id)
            }
        }
    }

    func testEveryPlaceholderIsKnown() {
        let known = Set(InsightSelector.placeholderValues(for: full).keys)
        for template in InsightLibrary.templates {
            XCTAssertTrue(template.placeholders.isSubset(of: known), "\(template.id) uses \(template.placeholders.subtracting(known))")
            XCTAssertNotNil(InsightSelector.fill(template.headline, with: InsightSelector.placeholderValues(for: full)), template.id)
            XCTAssertNotNil(InsightSelector.fill(template.body, with: InsightSelector.placeholderValues(for: full)), template.id)
        }
    }

    func testSelectionIsDeterministicPerDate() {
        let date = makeDate(2026, 3, 10, 8, 12)
        for slot in InsightSlot.allCases {
            let a = InsightSelector.pick(slot, context: full, date: date, calendar: calendar)
            let b = InsightSelector.pick(slot, context: full, date: makeDate(2026, 3, 10, 21), calendar: TestCalendars.make("America/New_York"))
            XCTAssertEqual(a, b, "same day, same insight")
        }
        var calm = full
        calm.outsideMetrics = []
        let ids = Set((0..<30).map { offset -> String in
            let day = DayMath.adding(days: offset, to: date, calendar: calendar)
            return InsightSelector.pick(.dailyHeadline, context: calm, date: day, calendar: calendar).id
        })
        XCTAssertGreaterThan(ids.count, 1, "different days vary")
    }

    func testNoPlaceholderEverLeaks() {
        let start = makeDate(2025, 1, 1)
        for offset in 0..<400 {
            let date = DayMath.adding(days: offset, to: start, calendar: calendar)
            for context in contexts {
                for slot in InsightSlot.allCases {
                    let insight = InsightSelector.pick(slot, context: context, date: date, calendar: calendar)
                    for text in [insight.headline, insight.body] {
                        XCTAssertFalse(text.contains("{") || text.contains("}"), "\(insight.id): \(text)")
                        XCTAssertFalse(text.isEmpty)
                    }
                }
            }
        }
    }

    func testOutOfRangeVitalsLeadAndDoctorNoteAfterThreeDays() {
        let date = makeDate(2026, 3, 10)
        let insight = InsightSelector.pick(.dailyHeadline, context: full, date: date, calendar: calendar)
        XCTAssertTrue(insight.id.hasPrefix("daily.vitals.persist"), insight.id)
        XCTAssertTrue(insight.body.contains("If this continues, consider checking in with a doctor."))
        var oneDay = full
        oneDay.outsideDays = 1
        let early = InsightSelector.pick(.dailyHeadline, context: oneDay, date: date, calendar: calendar)
        XCTAssertTrue(early.id.hasPrefix("daily.vitals."), early.id)
        XCTAssertFalse(early.body.contains("doctor"))
    }

    func testEmptyContextStillReturnsALine() {
        let date = makeDate(2026, 3, 10)
        XCTAssertEqual(InsightSelector.pick(.recoveryDetail, context: InsightContext(), date: date, calendar: calendar).id, "recovery.any")
        XCTAssertEqual(InsightSelector.pick(.dailyHeadline, context: InsightContext(), date: date, calendar: calendar).id, "daily.any.plain")
        XCTAssertEqual(InsightSelector.pick(.calibrating, context: InsightContext(), date: date, calendar: calendar).id, "calibrating.c")
    }

    func testFilledNumbersComeFromTheContext() {
        let values = InsightSelector.placeholderValues(for: full)
        XCTAssertEqual(values["name"], "Jordan")
        XCTAssertEqual(values["bedtime"], "22:40")
        XCTAssertEqual(values["need"], "8h 05m")
        XCTAssertEqual(values["shortfall"], "1h 25m")
        XCTAssertEqual(values["steps"], "12,486")
        XCTAssertEqual(values["Metric"], "Resting heart rate")
        XCTAssertEqual(values["nightsLeft"], "2 more nights")
        XCTAssertEqual(InsightSelector.placeholderValues(for: InsightContext(nightsRemaining: 1))["nightsLeft"], "1 more night")
        XCTAssertNil(InsightSelector.placeholderValues(for: InsightContext(name: "   "))["name"])
        XCTAssertNil(InsightSelector.fill("Hello {missing}", with: values))
        XCTAssertEqual(InsightSelector.placeholders(in: "{a} and {b}"), ["a", "b"])
    }
}
