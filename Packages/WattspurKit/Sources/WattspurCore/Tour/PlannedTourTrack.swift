import Foundation

/// The line of a planned tour, searchable by distance and position, with its grade everywhere. It
/// couples the elevation profile and the map (B-392) and colours both by slope (B-394). A tour has
/// no times, so unlike a ride (`RideTrack`) the distance along the line is the only axis.
public struct PlannedTourTrack: Sendable, Equatable {
    /// One place on the line, also between two points of the file.
    public struct Spot: Sendable, Equatable {
        /// Metres from the start.
        public var distance: Double
        public var latitude: Double
        public var longitude: Double
        /// Metres above sea level; `nil` where the tour has no height.
        public var altitude: Double?
        /// Percent, positive uphill; `nil` without height or on a very short tour.
        public var grade: Double?

        public init(distance: Double, latitude: Double, longitude: Double, altitude: Double? = nil, grade: Double? = nil) {
            self.distance = distance
            self.latitude = latitude
            self.longitude = longitude
            self.altitude = altitude
            self.grade = grade
        }
    }

    /// A piece of the elevation profile in one step of the slope. Neighbouring pieces share a point,
    /// so the line has no gap.
    public struct ProfilePiece: Sendable, Equatable, Identifiable {
        public var id: Int
        public var band: RouteSlope.Band?
        public var points: [PlannedTour.ProfilePoint]

        public init(id: Int, band: RouteSlope.Band?, points: [PlannedTour.ProfilePoint]) {
            self.id = id
            self.band = band
            self.points = points
        }
    }

    /// A distance this far before the start or behind the end still means the end, in metres.
    static let endTolerance = 50.0

    private let points: [PlannedTour.Point]
    /// Metres from the start to each point.
    private let distances: [Double]
    /// The smoothed heights over the distance, for the grade.
    private let smoothed: RideTrack

    public init(points: [PlannedTour.Point]) {
        self.points = points
        var distances: [Double] = []
        distances.reserveCapacity(points.count)
        var along = 0.0
        for (index, point) in points.enumerated() {
            if index > 0 {
                let previous = points[index - 1]
                along += GPXGeo.distance(previous.latitude, previous.longitude, point.latitude, point.longitude)
            }
            distances.append(along)
        }
        self.distances = distances
        // As for the ascent: the median of a few heights first, so a single jump in the file makes no
        // steep stretch; then the grade over 100 m of `RideTrack` (B-200).
        let heights = Self.median(points.compactMap(\.altitude),
                                  width: GPXSummaryParameters.standard.altitudeMedianPoints)
        var next = 0
        smoothed = RideTrack(samples: points.indices.map { index in
            var altitude: Double?
            if points[index].altitude != nil {
                altitude = heights[next]
                next += 1
            }
            return RideSample(time: Double(index), altitude: altitude, distance: distances[index])
        })
    }

    /// Each height replaced by the median of the `width` heights around it. The window shrinks on
    /// both sides alike towards the ends: a one-sided window would flatten a climb that starts or
    /// ends the tour.
    private static func median(_ heights: [Double], width: Int) -> [Double] {
        heights.indices.map { i in
            let half = min(width / 2, i, heights.count - 1 - i)
            return heights[(i - half)...(i + half)].sorted()[half]
        }
    }

    public var isEmpty: Bool { points.isEmpty }

    /// Metres along the whole line.
    public var length: Double { distances.last ?? 0 }

    /// `true` when the tour can be coloured by slope somewhere.
    public var hasSlope: Bool { stretches.contains { $0.band != nil } }

    /// The grade in percent around a distance in metres; `nil` without height there.
    public func grade(atDistance metres: Double) -> Double? {
        smoothed.grade(atDistanceKm: metres / 1000)
    }

    /// The place at a distance in metres, between the two points around it; `nil` clearly beyond
    /// the ends of the tour.
    public func spot(atDistance metres: Double) -> Spot? {
        guard !points.isEmpty, metres >= -Self.endTolerance, metres <= length + Self.endTolerance else { return nil }
        let along = min(max(metres, 0), length)
        // The first point at or behind the distance.
        var low = 0, high = points.count - 1
        while low < high {
            let mid = (low + high) / 2
            if distances[mid] < along { low = mid + 1 } else { high = mid }
        }
        guard low > 0 else { return spot(from: 0, to: 0, share: 0) }
        let span = distances[low] - distances[low - 1]
        return spot(from: low - 1, to: low, share: span > 0 ? (along - distances[low - 1]) / span : 1)
    }

    /// The place on the line nearest to a position, and how far away it is in metres.
    public func spot(nearestToLatitude latitude: Double, longitude: Double) -> (spot: Spot, metres: Double)? {
        guard !points.isEmpty else { return nil }
        let metresPerDegree = 111_320.0
        let cosine = cos(latitude * .pi / 180)
        // Flat coordinates around the position, in metres: good enough for the nearest place.
        func flat(_ point: PlannedTour.Point) -> (x: Double, y: Double) {
            ((point.longitude - longitude) * metresPerDegree * cosine, (point.latitude - latitude) * metresPerDegree)
        }
        var best = (from: 0, to: 0, share: 0.0, squared: Double.infinity)
        var a = flat(points[0])
        best.squared = a.x * a.x + a.y * a.y
        for index in points.indices.dropFirst() {
            let b = flat(points[index])
            let dx = b.x - a.x, dy = b.y - a.y
            let lengthSquared = dx * dx + dy * dy
            // How far along the segment the foot of the perpendicular lies.
            let share = lengthSquared > 0 ? min(max(-(a.x * dx + a.y * dy) / lengthSquared, 0), 1) : 0
            let x = a.x + share * dx, y = a.y + share * dy
            let squared = x * x + y * y
            if squared < best.squared { best = (index - 1, index, share, squared) }
            a = b
        }
        return (spot(from: best.from, to: best.to, share: best.share), best.squared.squareRoot())
    }

    private func spot(from: Int, to: Int, share: Double) -> Spot {
        func between(_ a: Double, _ b: Double) -> Double { a + (b - a) * share }
        let a = points[from], b = points[to]
        let distance = between(distances[from], distances[to])
        let altitude: Double? = switch (a.altitude, b.altitude) {
        case let (low?, high?): between(low, high)
        case let (low?, nil): share < 0.5 ? low : nil
        case let (nil, high?): share >= 0.5 ? high : nil
        case (nil, nil): nil
        }
        return Spot(distance: distance, latitude: between(a.latitude, b.latitude),
                    longitude: between(a.longitude, b.longitude), altitude: altitude,
                    grade: altitude == nil ? nil : grade(atDistance: distance))
    }

    /// The step of the stretch between two distances, by the grade in its middle.
    private func band(from start: Double, to end: Double) -> RouteSlope.Band? {
        grade(atDistance: (start + end) / 2).map(RouteSlope.Band.init(grade:))
    }

    /// The line in pieces of one step each, for the map; neighbouring pieces share a point.
    public var stretches: [RouteSlope.Stretch] {
        var result: [RouteSlope.Stretch] = []
        for index in points.indices.dropFirst() {
            let a = points[index - 1], b = points[index]
            // No colour between points without height, even where the neighbours would give a grade.
            let band = a.altitude == nil || b.altitude == nil ? nil : band(from: distances[index - 1], to: distances[index])
            if let last = result.indices.last, result[last].band == band {
                result[last].latitude.append(b.latitude)
                result[last].longitude.append(b.longitude)
            } else {
                result.append(RouteSlope.Stretch(band: band, latitude: [a.latitude, b.latitude],
                                                 longitude: [a.longitude, b.longitude]))
            }
        }
        return result
    }

    /// The elevation profile (about `count` points, `PlannedTour.profile`) in pieces of one step
    /// each; empty when the tour has fewer than two heights.
    public func profilePieces(count: Int = 400) -> [ProfilePiece] {
        let profile = PlannedTour.profile(of: points, count: count)
        var result: [ProfilePiece] = []
        for (a, b) in zip(profile, profile.dropFirst()) {
            let band = band(from: a.distance, to: b.distance)
            if let last = result.indices.last, result[last].band == band {
                result[last].points.append(b)
            } else {
                result.append(ProfilePiece(id: result.count, band: band, points: [a, b]))
            }
        }
        return result
    }
}
