import Foundation

/// The two ends of a filter slider (B-399, B-401); `nil` on a side means no limit there.
public struct ValueLimits: Sendable, Equatable, Hashable {
    public var lower: Double?
    public var upper: Double?

    public init(lower: Double? = nil, upper: Double? = nil) {
        self.lower = lower
        self.upper = upper
    }

    public var isSet: Bool { lower != nil || upper != nil }

    /// Both limits belong to the range.
    public func contains(_ value: Double) -> Bool {
        if let lower, value < lower { return false }
        if let upper, value > upper { return false }
        return true
    }

    /// Whether a value passes that a ride or tour may not have: with a limit, one without it does not.
    public func contains(optional value: Int?) -> Bool {
        guard isSet else { return true }
        return value.map { contains(Double($0)) } ?? false
    }
}

/// "10000:50000", with an empty side for no limit: how the Mac keeps the ride list's filter.
extension ValueLimits: RawRepresentable {
    public init?(rawValue: String) {
        let sides = rawValue.split(separator: ":", omittingEmptySubsequences: false)
        guard sides.count == 2, sides.allSatisfy({ $0.isEmpty || Double($0) != nil }) else { return nil }
        self.init(lower: Double(sides[0]), upper: Double(sides[1]))
    }

    public var rawValue: String {
        "\(lower.map { String($0) } ?? ""):\(upper.map { String($0) } ?? "")"
    }
}

/// The scale of a filter slider: from 0 to the largest value there is to choose from, rounded up to a
/// step that suits its size. A thumb at an end sets no limit.
public struct SliderScale: Sendable, Equatable {
    public var step: Double
    public var maximum: Double

    /// - Parameter steps: pairs of "up to this value" and the step there, ascending; larger values
    ///   take `coarsest`.
    private init(values: some Sequence<Double>, steps: [(upTo: Double, step: Double)], coarsest: Double) {
        let largest = max(values.max() ?? 0, 0)
        let step = steps.first { largest <= $0.upTo }?.step ?? coarsest
        self.step = step
        maximum = max((largest / step).rounded(.up), 1) * step
    }

    /// Kilometres in steps of 1, 5 or 10 km; values in metres.
    public static func distance(values: some Sequence<Double>) -> SliderScale {
        SliderScale(values: values, steps: [(50_000, 1_000), (200_000, 5_000)], coarsest: 10_000)
    }

    /// Metres of ascent in steps of 10, 50 or 100 m.
    public static func ascent(values: some Sequence<Int>) -> SliderScale {
        SliderScale(values: values.lazy.map(Double.init), steps: [(500, 10), (2_000, 50)], coarsest: 100)
    }

    public static func distance(_ tours: some Sequence<some PlannedTourListed>) -> SliderScale {
        distance(values: tours.map(\.distance))
    }

    public static func ascent(_ tours: some Sequence<some PlannedTourListed>) -> SliderScale {
        ascent(values: tours.compactMap(\.ascent))
    }

    /// Where the thumbs stand for the limits; limits beyond the scale stand at its ends.
    public func positions(of limits: ValueLimits) -> (low: Double, high: Double) {
        let low = min(max(limits.lower ?? 0, 0), maximum)
        return (low, max(min(limits.upper ?? maximum, maximum), low))
    }

    /// The limits for two thumb positions, snapped to the step.
    public func limits(low: Double, high: Double) -> ValueLimits {
        func snapped(_ value: Double) -> Double { min(max((value / step).rounded() * step, 0), maximum) }
        let low = snapped(low), high = max(snapped(high), low)
        return ValueLimits(lower: low > 0 ? low : nil, upper: high < maximum ? high : nil)
    }
}
