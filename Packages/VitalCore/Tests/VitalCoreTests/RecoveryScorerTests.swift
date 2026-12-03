import XCTest
@testable import VitalCore

final class RecoveryScorerTests: XCTestCase {
    let hrvHistory = [48.0, 50, 52, 54, 56, 58, 60].map { SourcedValue(value: $0, sourceID: "watch", sourceName: "Apple Watch") }
    let rhrHistory: [Double] = [53, 54, 55, 56, 57]

    func watch(_ value: Double) -> SourcedValue { SourcedValue(value: value, sourceID: "watch", sourceName: "Apple Watch") }

    func testExactlyAtBaselineScoresFiftyEight() throws {
        let result = try XCTUnwrap(RecoveryScorer.score(hrv: watch(54), hrvHistory: hrvHistory, restingHR: 55, restingHRHistory: rhrHistory,
                                                        sleepScore: 50, respiratoryRate: nil, respiratoryHistory: []))
        XCTAssertEqual(result.score, 58)
        XCTAssertEqual(result.band, .steady)
        XCTAssertEqual(RecoveryScorer.mapToScore(0), 58)
    }

    func testHRVMissingUsesRestingHR() throws {
        let result = try XCTUnwrap(RecoveryScorer.score(hrv: nil, hrvHistory: hrvHistory, restingHR: 52, restingHRHistory: rhrHistory,
                                                        sleepScore: nil, respiratoryRate: nil, respiratoryHistory: []))
        XCTAssertEqual(result.contributors.map { $0.metric }, [.restingHeartRate])
        XCTAssertGreaterThan(result.score, 58, "lower resting HR than usual lifts recovery")
    }

    func testRestingHRMissingUsesHRV() throws {
        let result = try XCTUnwrap(RecoveryScorer.score(hrv: watch(40), hrvHistory: hrvHistory, restingHR: nil, restingHRHistory: rhrHistory,
                                                        sleepScore: nil, respiratoryRate: nil, respiratoryHistory: []))
        XCTAssertEqual(result.contributors.map { $0.metric }, [.hrv])
        XCTAssertLessThan(result.score, 58)
    }

    func testBothMissingReturnsNil() {
        XCTAssertNil(RecoveryScorer.score(hrv: nil, hrvHistory: hrvHistory, restingHR: nil, restingHRHistory: rhrHistory,
                                          sleepScore: 90, respiratoryRate: 14, respiratoryHistory: [14, 14.2, 14.4]))
        // HRV from a source without its own history cannot be compared either.
        let oura = SourcedValue(value: 80, sourceID: "oura", sourceName: "Oura")
        XCTAssertNil(RecoveryScorer.score(hrv: oura, hrvHistory: hrvHistory, restingHR: nil, restingHRHistory: [],
                                          sleepScore: 90, respiratoryRate: nil, respiratoryHistory: []))
    }

    func testHRVComparedOnlyWithSameSource() throws {
        let mixed = hrvHistory + [100.0, 110, 120, 130, 140, 150, 160, 170].map { SourcedValue(value: $0, sourceID: "oura", sourceName: "Oura") }
        let result = try XCTUnwrap(RecoveryScorer.score(hrv: watch(54), hrvHistory: mixed, restingHR: nil, restingHRHistory: [],
                                                        sleepScore: nil, respiratoryRate: nil, respiratoryHistory: []))
        let hrv = try XCTUnwrap(result.contributors.first { $0.metric == .hrv })
        XCTAssertEqual(hrv.baseline?.median, 54)
        XCTAssertEqual(hrv.z, 0)
        XCTAssertEqual(result.score, 58)
    }

    func testExtremeZScoresAreClamped() throws {
        let result = try XCTUnwrap(RecoveryScorer.score(hrv: watch(1000), hrvHistory: hrvHistory, restingHR: 20, restingHRHistory: rhrHistory,
                                                        sleepScore: nil, respiratoryRate: nil, respiratoryHistory: []))
        XCTAssertEqual(result.contributors.first { $0.metric == .hrv }?.z, 3)
        XCTAssertEqual(result.contributors.first { $0.metric == .restingHeartRate }?.z, -3)
        XCTAssertEqual(result.score, 97)
        XCTAssertEqual(result.band, .thriving)

        let worst = try XCTUnwrap(RecoveryScorer.score(hrv: watch(1), hrvHistory: hrvHistory, restingHR: 200, restingHRHistory: rhrHistory,
                                                       sleepScore: 0, respiratoryRate: 40, respiratoryHistory: [14, 14.5, 15]))
        XCTAssertGreaterThanOrEqual(worst.score, 0)
        XCTAssertEqual(worst.band, .low)
        XCTAssertEqual(worst.contributors.first { $0.metric == .sleep }?.z, -2)
    }
}
