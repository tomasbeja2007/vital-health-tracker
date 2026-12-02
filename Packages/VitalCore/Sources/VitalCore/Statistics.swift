import Foundation

/// Robust statistics used for every personal baseline.
public enum Stats {
    /// Median of the values; nil when empty.
    public static func median(_ values: [Double]) -> Double? {
        let sorted = values.filter { $0.isFinite }.sorted()
        guard !sorted.isEmpty else { return nil }
        let mid = sorted.count / 2
        return sorted.count.isMultiple(of: 2) ? (sorted[mid - 1] + sorted[mid]) / 2 : sorted[mid]
    }

    /// Median absolute deviation (raw, unscaled); nil when empty. 0 when all values are equal.
    public static func mad(_ values: [Double]) -> Double? {
        guard let m = median(values) else { return nil }
        return median(values.filter { $0.isFinite }.map { abs($0 - m) })
    }

    public static func mean(_ values: [Double]) -> Double? {
        let finite = values.filter { $0.isFinite }
        guard !finite.isEmpty else { return nil }
        return finite.reduce(0, +) / Double(finite.count)
    }

    /// Population standard deviation; nil with fewer than 2 values.
    public static func standardDeviation(_ values: [Double]) -> Double? {
        let finite = values.filter { $0.isFinite }
        guard finite.count >= 2, let m = mean(finite) else { return nil }
        let variance = finite.reduce(0) { $0 + ($1 - m) * ($1 - m) } / Double(finite.count)
        return variance.squareRoot()
    }

    /// Linear-interpolated percentile, p in 0…1.
    public static func percentile(_ values: [Double], _ p: Double) -> Double? {
        let sorted = values.filter { $0.isFinite }.sorted()
        guard !sorted.isEmpty else { return nil }
        let rank = min(max(p, 0), 1) * Double(sorted.count - 1)
        let lower = Int(rank.rounded(.down))
        let upper = min(lower + 1, sorted.count - 1)
        let fraction = rank - Double(lower)
        return sorted[lower] + (sorted[upper] - sorted[lower]) * fraction
    }

    public static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        min(max(value, range.lowerBound), range.upperBound)
    }
}

/// How much history a baseline rests on.
public enum Calibration: Sendable, Equatable, Hashable {
    /// Fewer than 4 points; `remaining` more are needed.
    case calibrating(remaining: Int)
    /// 4–13 points: show the value with an "Early estimate" caption.
    case earlyEstimate
    /// 14 or more points.
    case established

    public static let minimumPoints = 4
    public static let establishedPoints = 14

    public init(points: Int) {
        if points < Self.minimumPoints {
            self = .calibrating(remaining: Self.minimumPoints - points)
        } else if points < Self.establishedPoints {
            self = .earlyEstimate
        } else {
            self = .established
        }
    }

    public var hasScore: Bool {
        if case .calibrating = self { return false }
        return true
    }
}

/// A personal baseline: rolling 30-day median with MAD spread.
public struct Baseline: Sendable, Codable, Hashable {
    public var median: Double
    /// Raw median absolute deviation.
    public var mad: Double
    public var count: Int

    /// MAD scaled to be comparable with a standard deviation (×1.4826), floored so that
    /// identical values never cause a divide-by-zero.
    public var spread: Double {
        let floor = max(abs(median) * 0.02, 0.01)
        return max(mad * 1.4826, floor)
    }

    /// The "usual range": median ± 2 spreads.
    public var usualRange: ClosedRange<Double> { (median - 2 * spread)...(median + 2 * spread) }

    /// The faint chart band: median ± 1 spread.
    public var band: ClosedRange<Double> { (median - spread)...(median + spread) }

    public var calibration: Calibration { Calibration(points: count) }

    public init(median: Double, mad: Double, count: Int) {
        self.median = median
        self.mad = mad
        self.count = count
    }

    /// Builds a baseline from raw values; nil when there are none.
    public init?(values: [Double]) {
        let finite = values.filter { $0.isFinite }
        guard let median = Stats.median(finite), let mad = Stats.mad(finite) else { return nil }
        self.init(median: median, mad: mad, count: finite.count)
    }

    /// Robust z-score, clamped to ±3.
    public func z(_ value: Double) -> Double {
        Stats.clamp((value - median) / spread, -3...3)
    }

    public func contains(_ value: Double) -> Bool { usualRange.contains(value) }

    /// Rolling baseline over `window` days strictly before `day` (today never counts toward its own baseline).
    public static func rolling(_ values: [(day: Date, value: Double)], before day: Date, window: Int = 30, calendar: Calendar) -> Baseline? {
        guard let start = calendar.date(byAdding: .day, value: -window, to: day) else { return nil }
        let inWindow = values.filter { $0.day >= start && $0.day < day }.map { $0.value }
        return Baseline(values: inWindow)
    }
}
