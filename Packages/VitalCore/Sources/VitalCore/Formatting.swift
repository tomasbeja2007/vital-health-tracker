import Foundation

/// Locale-free formatting used inside VitalCore (insight copy, supporting text).
/// The app layer may format again with the user's locale; these never depend on it.
public enum VitalFormat {
    /// U+2212 MINUS SIGN, used for every negative number.
    public static let minusSign = "\u{2212}"

    /// "7h 42m", "8h 05m", "45m".
    public static func duration(minutes: Double) -> String {
        guard minutes.isFinite else { return "0m" }
        let total = max(0, Int(minutes.rounded()))
        let hours = total / 60
        let rest = total % 60
        if hours == 0 { return "\(rest)m" }
        return "\(hours)h " + twoDigits(rest) + "m"
    }

    /// "22:40". Wraps any integer into 00:00–23:59.
    public static func clock(minutesSinceMidnight: Int) -> String {
        let wrapped = ((minutesSinceMidnight % 1440) + 1440) % 1440
        return twoDigits(wrapped / 60) + ":" + twoDigits(wrapped % 60)
    }

    /// "+8", "−3" (U+2212), "0".
    public static func signed(_ value: Double, digits: Int = 0) -> String {
        guard value.isFinite else { return "\u{2013}" }
        let magnitude = number(abs(value), digits: digits)
        let rounded = roundedValue(value, digits: digits)
        if rounded > 0 { return "+" + magnitude }
        if rounded < 0 { return minusSign + magnitude }
        return magnitude
    }

    /// "12,486", "14.6", "−3". Comma grouping, dot decimal, U+2212 for negatives.
    public static func number(_ value: Double, digits: Int = 0) -> String {
        guard value.isFinite else { return "\u{2013}" }
        let places = min(max(digits, 0), 6)
        let scale = power10(places)
        let scaled = (abs(value) * Double(scale)).rounded()
        guard scaled < 9.0e17 else { return "\u{2013}" }
        let units = Int64(scaled)
        let integerPart = units / scale
        let fraction = units % scale
        var result = grouped(integerPart)
        if places > 0 {
            var fractionText = String(fraction)
            while fractionText.count < places { fractionText = "0" + fractionText }
            result += "." + fractionText
        }
        if value < 0 && units != 0 { result = minusSign + result }
        return result
    }

    // MARK: helpers

    static func twoDigits(_ value: Int) -> String {
        value < 10 && value >= 0 ? "0\(value)" : "\(value)"
    }

    static func power10(_ places: Int) -> Int64 {
        var result: Int64 = 1
        for _ in 0..<places { result *= 10 }
        return result
    }

    static func roundedValue(_ value: Double, digits: Int) -> Double {
        let scale = Double(power10(min(max(digits, 0), 6)))
        return (value * scale).rounded() / scale
    }

    static func grouped(_ value: Int64) -> String {
        let characters = Array(String(value))
        var result = ""
        for (index, character) in characters.enumerated() {
            if index > 0 && (characters.count - index) % 3 == 0 { result.append(",") }
            result.append(character)
        }
        return result
    }
}
