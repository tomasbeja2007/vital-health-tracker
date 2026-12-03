import Foundation

/// The four scene moods. Dawn 05:00–08:59, day 09:00–16:59, dusk 17:00–20:29, night otherwise.
public enum TimeOfDay: String, Sendable, Codable, CaseIterable, Hashable {
    case dawn, day, dusk, night

    public init(date: Date, calendar: Calendar) {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let minutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)
        switch minutes {
        case 300..<540: self = .dawn
        case 540..<1020: self = .day
        case 1020..<1230: self = .dusk
        default: self = .night
        }
    }
}
