import Foundation

/// A planned tour as the list shows it (B-373): the figures and a thinned line for the preview,
/// as a plain value, so the iPhone reads it once off the main thread and never in a view's body.
public struct PlannedTourSummary: Sendable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var createdAt: Date
    public var source: PlannedTour.Source
    /// Metres along the line.
    public var distance: Double
    public var ascent: Int?
    public var descent: Int?
    public var isLoop: Bool
    public var pointCount: Int
    /// At most `PlannedTour.previewPointCount` points of the line, for the small preview.
    public var preview: [PlannedTour.Point]
    /// Bicycle, car or motorcycle (B-398).
    public var kind: BikeKind

    public init(id: UUID, name: String, createdAt: Date, source: PlannedTour.Source, distance: Double,
                ascent: Int?, descent: Int?, isLoop: Bool, pointCount: Int, preview: [PlannedTour.Point],
                kind: BikeKind = .bike) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.source = source
        self.distance = distance
        self.ascent = ascent
        self.descent = descent
        self.isLoop = isLoop
        self.pointCount = pointCount
        self.preview = preview
        self.kind = kind
    }
}

/// A planned tour in the trash, with when it was trashed (B-373), like `PhoneDatabase.TrashedRide`.
public struct TrashedPlannedTour: Sendable, Equatable, Identifiable {
    public var tour: PlannedTourSummary
    public var deletedAt: Date
    public var id: UUID { tour.id }

    public init(tour: PlannedTourSummary, deletedAt: Date) {
        self.tour = tour
        self.deletedAt = deletedAt
    }

    /// Days until it is deleted for good, rounded up: `days` right after trashing.
    public func daysLeft(days: Int = 30, now: Date = .now) -> Int {
        let end = deletedAt.addingTimeInterval(TimeInterval(days) * 86_400)
        return max(0, Int((end.timeIntervalSince(now) / 86_400).rounded(.up)))
    }
}

/// What the tour lists filter by: the summaries on the iPhone, the stored tours on the Mac.
public protocol PlannedTourListed {
    var name: String { get }
    var source: PlannedTour.Source { get }
    var distance: Double { get }
    var ascent: Int? { get }
    var isLoop: Bool { get }
    var kind: BikeKind { get }
}

extension PlannedTourSummary: PlannedTourListed {}

extension Sequence where Element: PlannedTourListed {
    /// The tours of one sport (B-398): bicycle tours, or the car and motorcycle tours.
    public func tours(of sport: Sport) -> [Element] { filter { $0.kind.sport == sport } }
}

/// The two ends of a filter slider (B-399); `nil` on a side means no limit there.
public struct ValueLimits: Sendable, Equatable {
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
}

/// The scale of a filter slider (B-399): from 0 to the largest value of the tours shown, rounded up
/// to a step that suits its size. A thumb at an end sets no limit.
public struct SliderScale: Sendable, Equatable {
    public var step: Double
    public var maximum: Double

    /// - Parameter steps: pairs of "up to this value" and the step there, ascending; larger values
    ///   take `coarsest`.
    init(values: [Double], steps: [(upTo: Double, step: Double)], coarsest: Double) {
        let largest = max(values.max() ?? 0, 0)
        let step = steps.first { largest <= $0.upTo }?.step ?? coarsest
        self.step = step
        maximum = max((largest / step).rounded(.up), 1) * step
    }

    /// Kilometres in steps of 1, 5 or 10 km; values in metres.
    public static func distance(_ tours: some Sequence<some PlannedTourListed>) -> SliderScale {
        SliderScale(values: tours.map(\.distance), steps: [(50_000, 1_000), (200_000, 5_000)], coarsest: 10_000)
    }

    /// Metres of ascent in steps of 10, 50 or 100 m.
    public static func ascent(_ tours: some Sequence<some PlannedTourListed>) -> SliderScale {
        SliderScale(values: tours.compactMap { $0.ascent.map(Double.init) }, steps: [(500, 10), (2_000, 50)], coarsest: 100)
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

/// Search and filters of the tour lists (B-373, B-399): the name, length and ascent between two
/// limits, car or motorcycle, loop or one way, and where the tour comes from.
public struct PlannedTourFilter: Sendable, Equatable {
    /// Loop or from A to B.
    public enum Shape: String, CaseIterable, Identifiable, Sendable {
        case all, loop, oneWay
        public var id: Self { self }
    }

    public var text = ""
    /// Metres.
    public var distance = ValueLimits()
    /// Metres up; with a limit, tours without heights do not pass.
    public var ascent = ValueLimits()
    /// `.car` or `.motorcycle` among the vehicle tours; `nil` for both.
    public var kind: BikeKind?
    public var shape = Shape.all
    /// `nil` for every source.
    public var source: PlannedTour.Source?

    public init(text: String = "", distance: ValueLimits = ValueLimits(), ascent: ValueLimits = ValueLimits(),
                kind: BikeKind? = nil, shape: Shape = .all, source: PlannedTour.Source? = nil) {
        self.text = text
        self.distance = distance
        self.ascent = ascent
        self.kind = kind
        self.shape = shape
        self.source = source
    }

    /// Whether a filter is set (the search does not count).
    public var hasFilters: Bool { distance.isSet || ascent.isSet || kind != nil || shape != .all || source != nil }
    public var isActive: Bool { hasFilters || !trimmedText.isEmpty }

    /// Takes every filter back; the search text stays.
    public mutating func reset() { self = PlannedTourFilter(text: text) }

    /// The filter for the list of one sport (B-398): a car or motorcycle picked under "Vehicles"
    /// does not hide every bicycle tour.
    public func resolved(sport: Sport) -> PlannedTourFilter {
        var filter = self
        if filter.kind?.sport != sport { filter.kind = nil }
        return filter
    }

    private var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    public func matches(_ tour: some PlannedTourListed) -> Bool {
        let search = trimmedText
        if !search.isEmpty, !tour.name.localizedStandardContains(search) { return false }
        if !distance.contains(tour.distance) { return false }
        if ascent.isSet {
            guard let metres = tour.ascent, ascent.contains(Double(metres)) else { return false }
        }
        if let kind, tour.kind != kind { return false }
        switch shape {
        case .all: break
        case .loop: if !tour.isLoop { return false }
        case .oneWay: if tour.isLoop { return false }
        }
        if let source, tour.source != source { return false }
        return true
    }

    /// The tours that pass, in the given order.
    public func apply<Tour: PlannedTourListed>(_ tours: [Tour]) -> [Tour] {
        tours.filter { matches($0) }
    }
}

extension PlannedTour {
    /// Points of the list's preview: enough for a small line, little to keep in memory.
    public static let previewPointCount = 64

    /// Every n-th point so that at most `count` remain; first and last always stay.
    public static func thinned(_ points: [Point], to count: Int) -> [Point] {
        guard count >= 2, points.count > count else { return points }
        let step = Double(points.count - 1) / Double(count - 1)
        return (0..<count).map { points[Int((Double($0) * step).rounded())] }
    }

    /// One point of the elevation profile.
    public struct ProfilePoint: Sendable, Equatable {
        /// Metres from the start.
        public var distance: Double
        /// Metres above sea level.
        public var altitude: Double
    }

    /// The heights over the distance (B-373), thinned to about `count` points evenly along the
    /// distance; empty when the line has fewer than two heights.
    public static func profile(of points: [Point], count: Int = 300) -> [ProfilePoint] {
        var all: [ProfilePoint] = []
        all.reserveCapacity(points.count)
        var along = 0.0
        var previous: Point?
        for point in points {
            if let previous {
                along += GPXGeo.distance(previous.latitude, previous.longitude, point.latitude, point.longitude)
            }
            previous = point
            if let altitude = point.altitude { all.append(ProfilePoint(distance: along, altitude: altitude)) }
        }
        guard all.count >= 2 else { return [] }
        guard all.count > count, count >= 2, let total = all.last?.distance, total > 0 else { return all }
        // The first point at or after each step along the distance, so long flat parts do not get
        // more points than short steep ones.
        var result: [ProfilePoint] = []
        result.reserveCapacity(count)
        var next = 0.0
        let step = total / Double(count - 1)
        for point in all where point.distance >= next {
            result.append(point)
            next = point.distance + step
        }
        if let last = all.last, result.last != last { result.append(last) }
        return result
    }

    /// The lowest and highest point of the line; `nil` without heights.
    public static func altitudeRange(of points: [Point]) -> ClosedRange<Double>? {
        let heights = points.compactMap(\.altitude)
        guard let low = heights.min(), let high = heights.max() else { return nil }
        return low...high
    }
}
