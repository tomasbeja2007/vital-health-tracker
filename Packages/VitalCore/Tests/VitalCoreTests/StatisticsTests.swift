import XCTest
@testable import VitalCore

final class StatisticsTests: XCTestCase {
    func testCalibrationThresholds() {
        XCTAssertEqual(Calibration(points: 0), .calibrating(remaining: 4))
        XCTAssertEqual(Calibration(points: 3), .calibrating(remaining: 1))
        XCTAssertFalse(Calibration(points: 3).hasScore)
        XCTAssertEqual(Calibration(points: 4), .earlyEstimate)
        XCTAssertTrue(Calibration(points: 4).hasScore)
        XCTAssertEqual(Calibration(points: 13), .earlyEstimate)
        XCTAssertEqual(Calibration(points: 14), .established)
    }

    func testBaselineCalibrationFollowsPointCount() {
        XCTAssertEqual(Baseline(values: [50, 52, 54])?.calibration, .calibrating(remaining: 1))
        XCTAssertEqual(Baseline(values: [50, 52, 54, 56])?.calibration, .earlyEstimate)
        XCTAssertEqual(Baseline(values: Array(repeating: 50.0, count: 13))?.calibration, .earlyEstimate)
        XCTAssertEqual(Baseline(values: Array(repeating: 50.0, count: 14))?.calibration, .established)
        XCTAssertNil(Baseline(values: []))
    }

    func testMedianAndMADResistOutliers() throws {
        let values: [Double] = [50, 52, 54, 55, 56, 58, 300]
        XCTAssertEqual(Stats.median(values), 55)
        XCTAssertEqual(Stats.mad(values), 3)
        let baseline = try XCTUnwrap(Baseline(values: values))
        XCTAssertEqual(baseline.spread, 3 * 1.4826, accuracy: 1e-9)
        XCTAssertEqual(baseline.z(300), 3, "z-scores are clamped")
        XCTAssertEqual(baseline.z(-1000), -3)
        XCTAssertEqual(Stats.median([1, 2, 3, 4]), 2.5)
    }

    func testAllEqualValuesNeverDivideByZero() throws {
        let baseline = try XCTUnwrap(Baseline(values: [60, 60, 60, 60, 60]))
        XCTAssertEqual(baseline.mad, 0)
        XCTAssertGreaterThan(baseline.spread, 0)
        XCTAssertEqual(baseline.z(60), 0)
        let z = baseline.z(61)
        XCTAssertTrue(z.isFinite)
        XCTAssertEqual(z, 1 / 1.2, accuracy: 1e-9)
        XCTAssertTrue(baseline.contains(60))
    }

    func testRollingBaselineExcludesTheDayItself() throws {
        let calendar = TestCalendars.newYork
        let day = makeDate(2026, 3, 10, calendar: calendar)
        var values: [(day: Date, value: Double)] = (1...5).map { (day: DayMath.adding(days: -$0, to: day, calendar: calendar), value: 10) }
        values.append((day: day, value: 100))
        values.append((day: DayMath.adding(days: -40, to: day, calendar: calendar), value: 1000))
        let baseline = try XCTUnwrap(Baseline.rolling(values, before: day, calendar: calendar))
        XCTAssertEqual(baseline.median, 10)
        XCTAssertEqual(baseline.count, 5)
    }

    func testStandardDeviationAndPercentile() {
        XCTAssertNil(Stats.standardDeviation([1]))
        XCTAssertEqual(Stats.standardDeviation([2, 4]) ?? -1, 1, accuracy: 1e-12)
        XCTAssertEqual(Stats.percentile([0, 10], 0.5) ?? -1, 5, accuracy: 1e-12)
    }
}
