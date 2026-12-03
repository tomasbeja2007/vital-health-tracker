import SwiftUI
import VitalCore

/// One Health Monitor row: the reading, the verdict and 14 nights of history (display units).
struct HealthMonitorRowItem: Identifiable {
    let reading: VitalsReading
    let isWithin: Bool
    let outsideDays: Int
    let spark: [Double]
    var id: MetricKind { reading.kind }
}

@Observable
final class HealthMonitorModel {
    private(set) var rows: [HealthMonitorRowItem] = []
    private(set) var missing: [VitalsMissingItem] = []
    private(set) var withinCount = 0
    private(set) var total = 0
    private(set) var showsDoctorNote = false
    private(set) var isLoaded = false

    /// Vitals outside the range for three days or more.
    var persistent: [HealthMonitorRowItem] { rows.filter { !$0.isWithin && $0.outsideDays >= 3 } }

    func load(day: Date, services: AppServices) async {
        let repository = services.repository
        let units = VitalsUnits(mode: services.settings.units)
        let report = await repository.report(for: day)
        let result = report.healthMonitor
        var built: [HealthMonitorRowItem] = []
        var absent: [VitalsMissingItem] = []

        for item in result.items {
            let history = await repository.series(item.metric, days: 14, endingOn: day)
            let scale = units.scale(for: item.metric, reference: item.baseline?.median ?? item.value)
            guard let reading = VitalsReading(kind: item.metric, raw: item.value, rawBaseline: item.baseline,
                                              units: units, within: item.isWithin) else {
                absent.append(VitalsMissingItem(kind: item.metric, hint: VitalsCatalog.deviceHint(item.metric)))
                continue
            }
            built.append(HealthMonitorRowItem(reading: reading, isWithin: item.isWithin,
                                              outsideDays: item.consecutiveOutsideDays,
                                              spark: history.map { scale.apply($0.value) }))
        }
        for kind in result.unavailable {
            let baseline = await repository.baseline(kind, on: day)
            absent.append(VitalsMissingItem(kind: kind,
                                            hint: VitalsMissingHint.text(kind, report: report, baseline: baseline, units: units)))
        }

        rows = built
        missing = absent
        withinCount = result.withinCount
        total = result.total
        showsDoctorNote = result.showsDoctorNote
        isLoaded = true
    }
}
