import XCTest
@testable import VitalCore

final class DayMathTests: XCTestCase {
    let calendar = TestCalendars.newYork

    func testNightWindowIsSixPMToTwoPM() {
        let window = DayMath.nightWindow(forWakeDay: makeDate(2026, 3, 10, 9), calendar: calendar)
        XCTAssertEqual(window.start, makeDate(2026, 3, 9, 18))
        XCTAssertEqual(window.end, makeDate(2026, 3, 10, 14))
        XCTAssertEqual(window.duration, 20 * 3600)
    }

    func testNightWindowAcrossDSTForwardAndBack() {
        // Clocks go forward on Sun Mar 8 2026 and back on Sun Nov 1 2026 in New York.
        let spring = DayMath.nightWindow(forWakeDay: makeDate(2026, 3, 8), calendar: calendar)
        XCTAssertEqual(spring.duration, 19 * 3600)
        XCTAssertEqual(calendar.component(.hour, from: spring.end), 14)
        let autumn = DayMath.nightWindow(forWakeDay: makeDate(2026, 11, 1), calendar: calendar)
        XCTAssertEqual(autumn.duration, 21 * 3600)
        XCTAssertEqual(calendar.component(.hour, from: autumn.start), 18)
    }

    func testDaysAcrossDSTAreLocalMidnights() {
        let days = DayMath.days(from: makeDate(2026, 3, 6, 15), to: makeDate(2026, 3, 10, 1), calendar: calendar)
        XCTAssertEqual(days.count, 5)
        for (offset, day) in days.enumerated() {
            XCTAssertEqual(calendar.component(.hour, from: day), 0)
            XCTAssertEqual(calendar.component(.day, from: day), 6 + offset)
        }
        XCTAssertTrue(DayMath.days(from: makeDate(2026, 3, 10), to: makeDate(2026, 3, 9), calendar: calendar).isEmpty)
        // Clocks go forward at 02:00 on Sun Mar 8 2026, so Mar 8 → Mar 9 is the 23-hour day.
        let next = DayMath.adding(days: 1, to: makeDate(2026, 3, 8), calendar: calendar)
        XCTAssertEqual(next, makeDate(2026, 3, 9))
        XCTAssertEqual(next.timeIntervalSince(makeDate(2026, 3, 8)), 23 * 3600, "a 23-hour calendar day")
        XCTAssertEqual(DayMath.dayCount(from: makeDate(2026, 3, 7), to: makeDate(2026, 3, 9, 23), calendar: calendar), 2)
    }

    func testMinutesHelpers() {
        XCTAssertEqual(DayMath.minutesSinceMidnight(makeDate(2026, 3, 10, 7, 26), calendar: calendar), 446)
        XCTAssertEqual(DayMath.minutesSinceNoon(makeDate(2026, 3, 10, 22, 0), calendar: calendar), 600)
        XCTAssertEqual(DayMath.minutesSinceNoon(makeDate(2026, 3, 10, 0, 30), calendar: calendar), 750)
        XCTAssertEqual(DayMath.date(on: makeDate(2026, 3, 10), minutesFromMidnight: -55, calendar: calendar), makeDate(2026, 3, 9, 23, 5))
        XCTAssertEqual(DayMath.date(on: makeDate(2026, 3, 10), minutesFromMidnight: 1500, calendar: calendar), makeDate(2026, 3, 11, 1, 0))
    }

    func testTimeOfDayBoundaries() {
        func tod(_ hour: Int, _ minute: Int) -> TimeOfDay { TimeOfDay(date: makeDate(2026, 3, 10, hour, minute), calendar: calendar) }
        XCTAssertEqual(tod(4, 59), .night)
        XCTAssertEqual(tod(5, 0), .dawn)
        XCTAssertEqual(tod(8, 59), .dawn)
        XCTAssertEqual(tod(9, 0), .day)
        XCTAssertEqual(tod(16, 59), .day)
        XCTAssertEqual(tod(17, 0), .dusk)
        XCTAssertEqual(tod(20, 29), .dusk)
        XCTAssertEqual(tod(20, 30), .night)
    }

    func testFormatting() {
        XCTAssertEqual(VitalFormat.duration(minutes: 462), "7h 42m")
        XCTAssertEqual(VitalFormat.duration(minutes: 485), "8h 05m")
        XCTAssertEqual(VitalFormat.duration(minutes: 45), "45m")
        XCTAssertEqual(VitalFormat.duration(minutes: -5), "0m")
        XCTAssertEqual(VitalFormat.clock(minutesSinceMidnight: 1360), "22:40")
        XCTAssertEqual(VitalFormat.clock(minutesSinceMidnight: -80), "22:40")
        XCTAssertEqual(VitalFormat.clock(minutesSinceMidnight: 420), "07:00")
        XCTAssertEqual(VitalFormat.signed(8), "+8")
        XCTAssertEqual(VitalFormat.signed(-3), "\u{2212}3")
        XCTAssertEqual(VitalFormat.signed(0.2), "0")
        XCTAssertEqual(VitalFormat.signed(1.25, digits: 1), "+1.3")
        XCTAssertEqual(VitalFormat.number(12486), "12,486")
        XCTAssertEqual(VitalFormat.number(1_234_567.891, digits: 2), "1,234,567.89")
        XCTAssertEqual(VitalFormat.number(14.6, digits: 1), "14.6")
        XCTAssertEqual(VitalFormat.number(-3), "\u{2212}3")
        XCTAssertEqual(VitalFormat.number(999), "999")
        XCTAssertEqual(VitalFormat.number(0.04, digits: 1), "0.0")
    }
}
