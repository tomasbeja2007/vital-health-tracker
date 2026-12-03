import SwiftUI
import VitalCore

/// Sample night used by previews and the Component Gallery (23:12 → 07:26, Jordan's demo night).
enum DesignSamples {
    static let nightStart: Date = Calendar.current.date(bySettingHour: 23, minute: 12, second: 0, of: .now) ?? .now
    static var nightEnd: Date { nightStart.addingTimeInterval(494 * 60) }

    static var segments: [SleepStageSegment] {
        let plan: [(SleepStage, Double, Double)] = [
            (.awake, 0, 14), (.core, 14, 40), (.deep, 40, 82), (.core, 82, 110), (.rem, 110, 128), (.core, 128, 150),
            (.deep, 150, 178), (.core, 178, 210), (.awake, 210, 214), (.rem, 214, 240), (.core, 240, 290),
            (.deep, 290, 302), (.core, 302, 330), (.rem, 330, 352), (.core, 352, 400), (.awake, 400, 406),
            (.rem, 406, 436), (.core, 436, 486), (.awake, 486, 494)
        ]
        return plan.map { item in
            SleepStageSegment(start: nightStart.addingTimeInterval(item.1 * 60),
                              end: nightStart.addingTimeInterval(item.2 * 60), stage: item.0)
        }
    }

    static let zoneMinutes: [Int: Double] = [1: 37, 2: 24, 3: 26, 4: 10, 5: 2]
    static let zoneBounds: [Int: ClosedRange<Int>] = [1: 118...131, 2: 131...144, 3: 144...157, 4: 157...170, 5: 170...184]
    static let hrvWeek: [Double] = [51, 49, 55, 53, 57, 58, 62]
    static let restingWeek: [Double] = [56, 57, 55, 55, 54, 53, 52]
}

#Preview("Dark") {
    Hypnogram(segments: DesignSamples.segments, start: DesignSamples.nightStart, end: DesignSamples.nightEnd)
        .padding(16)
        .glassCard()
        .designPreview(.dark)
}

#Preview("Light") {
    Hypnogram(segments: DesignSamples.segments, start: DesignSamples.nightStart, end: DesignSamples.nightEnd)
        .padding(16)
        .glassCard()
        .designPreview(.light)
}
