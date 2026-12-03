import SwiftUI
import VitalCore

/// Precomputed presentation for one Today ring, so the views stay free of branching.
struct TodayRingItem: Identifiable {
    enum Mode { case value, dimmed, calibrating, ghost }
    enum Centre { case score(Int), nights(done: Int, of: Int), dash }

    var id: String
    var title: LocalizedStringKey
    var value: Double
    var color: Color
    var range: ClosedRange<Double>?
    var mode: Mode
    var centre: Centre
    var route: Route?
    var accessibility: String

    static let ringKinds = ["sleep", "recovery", "effort"]
}

enum TodayRings {
    /// The three rings for the current state of the model.
    static func items(for model: TodayModel) -> [TodayRingItem] {
        if let remaining = model.calibratingRemaining {
            return calibrating(remaining: remaining)
        }
        guard model.phase == .ready, let report = model.ringReport else { return ghosts() }
        let mode: TodayRingItem.Mode = model.showsYesterday ? .dimmed : .value
        let day = report.day
        let sleep = report.sleep?.score
        let recovery = report.recovery
        let effort = report.effort.score
        let range = report.suggestedEffort.map { Double($0.lowerBound)...Double($0.upperBound) }
        return [
            item("sleep", "Sleep", score: sleep, color: Theme.sleep, mode: mode, route: .sleep(day),
                 label: TodayCopy.scoreAccessibility(String(localized: "Sleep"), value: sleep)),
            item("recovery", "Recovery", score: recovery?.score,
                 color: recovery.map { Theme.color(for: $0.band) } ?? Theme.thriving, mode: mode, route: .recovery(day),
                 label: TodayCopy.scoreAccessibility(String(localized: "Recovery"), value: recovery?.score, band: recovery?.band)),
            item("effort", "Effort", score: effort, color: Theme.effort, range: range, mode: mode, route: .effort(day),
                 label: TodayCopy.scoreAccessibility(String(localized: "Effort"), value: effort))
        ]
    }

    private static func item(_ id: String, _ title: LocalizedStringKey, score: Int?, color: Color,
                             range: ClosedRange<Double>? = nil, mode: TodayRingItem.Mode,
                             route: Route, label: String) -> TodayRingItem {
        guard let score else {
            return TodayRingItem(id: id, title: title, value: 0, color: color, range: nil, mode: .ghost,
                                 centre: .dash, route: route, accessibility: label)
        }
        return TodayRingItem(id: id, title: title, value: Double(score), color: color, range: range, mode: mode,
                             centre: .score(score), route: route, accessibility: label)
    }

    private static func calibrating(remaining: Int) -> [TodayRingItem] {
        let done = max(0, Calibration.minimumPoints - remaining)
        let label = String(localized: "Calibrating, \(done) of \(Calibration.minimumPoints) nights")
        return zip(TodayRingItem.ringKinds, [Theme.sleep, Theme.thriving, Theme.effort]).map { kind, color in
            TodayRingItem(id: kind, title: title(kind), value: 0, color: color, range: nil, mode: .calibrating,
                          centre: .nights(done: done, of: Calibration.minimumPoints), route: nil,
                          accessibility: label)
        }
    }

    private static func ghosts() -> [TodayRingItem] {
        zip(TodayRingItem.ringKinds, [Theme.sleep, Theme.thriving, Theme.effort]).map { kind, color in
            TodayRingItem(id: kind, title: title(kind), value: 0, color: color, range: nil, mode: .ghost,
                          centre: .dash, route: nil, accessibility: String(localized: "No score yet"))
        }
    }

    private static func title(_ kind: String) -> LocalizedStringKey {
        switch kind {
        case "sleep": "Sleep"
        case "recovery": "Recovery"
        default: "Effort"
        }
    }
}
