import XCTest
@testable import VitalCore

final class EffortTests: XCTestCase {
    let zones = HeartRateZones(resting: 50, max: 190)   // reserve 140
    let start = makeDate(2026, 3, 10, 18)

    func testZonesFromHeartRateReserve() {
        XCTAssertNil(zones.zone(for: 119))
        XCTAssertEqual(zones.zone(for: 125), 1)
        XCTAssertEqual(zones.zone(for: 145), 2)
        XCTAssertEqual(zones.zone(for: 160), 3)
        XCTAssertEqual(zones.zone(for: 170), 4)
        XCTAssertEqual(zones.zone(for: 185), 5)
        XCTAssertEqual(zones.zone(for: 200), 5)
        XCTAssertEqual(zones.bounds(1), 120...133)
        XCTAssertEqual(zones.bounds(5), 176...190)
        XCTAssertNil(HeartRateZones(resting: 60, max: 60).zone(for: 150), "no reserve, no zones")
    }

    func testTrimpMapsToPercent() {
        // Demo day: Z1 37 · Z2 24 · Z3 26 · Z4 10 · Z5 2 → TRIMP 213 → 62 %.
        XCTAssertEqual(EffortScorer.effortScore(trimp: 213), 62)
        XCTAssertEqual(EffortScorer.effortScore(trimp: 0), 0)
        XCTAssertEqual(EffortScorer.effortScore(trimp: 10_000), 100)
    }

    func testScoreFromHeartSamples() {
        let samples = (0..<30).map { HeartSample(date: start.addingTimeInterval(Double($0) * 60), bpm: 160) }
        let result = EffortScorer.score(heartSamples: samples, zones: zones)
        XCTAssertEqual(result.zoneMinutes[3] ?? 0, 30, accuracy: 0.001)
        XCTAssertEqual(result.trimp, 90, accuracy: 0.001)
        XCTAssertEqual(result.score, 34)
        XCTAssertFalse(result.estimatedFromMovement)
    }

    func testSampleDurationIsCappedAtFiveMinutes() {
        let samples = [HeartSample(date: start, bpm: 160), HeartSample(date: start.addingTimeInterval(3600), bpm: 160)]
        let result = EffortScorer.score(heartSamples: samples, zones: zones)
        XCTAssertEqual(result.zoneMinutes[3] ?? 0, 6, accuracy: 0.001)
    }

    func testNoHeartRateFallsBackToMovement() {
        let baseline = Baseline(median: 520, mad: 50, count: 30)
        let atBaseline = EffortScorer.scoreFromMovement(activeEnergy: 520, baseline: baseline)
        XCTAssertTrue(atBaseline.estimatedFromMovement)
        XCTAssertEqual(atBaseline.score, 45)
        let busier = EffortScorer.scoreFromMovement(activeEnergy: 1040, baseline: baseline)
        XCTAssertGreaterThan(busier.score, atBaseline.score)
        let none = EffortScorer.scoreFromMovement(activeEnergy: nil, baseline: nil)
        XCTAssertEqual(none.score, 0)
        XCTAssertTrue(none.estimatedFromMovement)
        XCTAssertEqual(EffortScorer.scoreFromMovement(activeEnergy: 500, baseline: nil).score, 45)
        XCTAssertEqual(EffortScorer.score(heartSamples: [], zones: zones).score, 0)
    }

    func testMaxHeartRateEstimate() {
        XCTAssertEqual(MaxHeartRate.estimate(observedDailyMaxima: [], age: nil), 190, "unknown age and no history")
        XCTAssertEqual(MaxHeartRate.estimate(observedDailyMaxima: [], age: 35), 183.5, accuracy: 0.001)
        XCTAssertEqual(MaxHeartRate.estimate(observedDailyMaxima: Array(repeating: 180, count: 9), age: nil), 190, "needs 10 days")
        XCTAssertEqual(MaxHeartRate.estimate(observedDailyMaxima: Array(repeating: 180, count: 10), age: 35), 180, accuracy: 0.001)
        let noisy = Array(repeating: 175.0, count: 40) + [250, 240]   // implausible spikes are ignored
        XCTAssertEqual(MaxHeartRate.estimate(observedDailyMaxima: noisy, age: nil), 175, accuracy: 0.001)
    }

    func testSuggestedRangePerBand() {
        XCTAssertEqual(EffortScorer.suggestedRange(for: .thriving), 60...85)
        XCTAssertEqual(EffortScorer.suggestedRange(for: .steady), 40...65)
        XCTAssertEqual(EffortScorer.suggestedRange(for: .low), 15...40)
    }

    func testWorkoutEffort() {
        let end = start.addingTimeInterval(30 * 60)
        let workout = WorkoutSummary(id: "w1", kind: .run, start: start, end: end, averageHeartRate: 160)
        let samples = (0..<30).map { HeartSample(date: start.addingTimeInterval(Double($0) * 60), bpm: 160) }
        XCTAssertEqual(EffortScorer.workoutEffort(workout, heartSamples: samples, zones: zones).effort, 34)
        // Average heart rate only: 30 min in zone 3.
        XCTAssertEqual(EffortScorer.workoutEffort(workout, heartSamples: [], zones: zones).effort, 34)
        let unknown = WorkoutSummary(id: "w2", kind: .yoga, start: start, end: end)
        XCTAssertEqual(EffortScorer.workoutEffort(unknown, heartSamples: [], zones: zones).effort, 0)
        XCTAssertEqual(EffortScorer.workoutEffort(unknown, heartSamples: [], zones: zones).id, "w2")
    }
}
