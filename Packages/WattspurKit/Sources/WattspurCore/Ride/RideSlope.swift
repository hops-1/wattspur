import Foundation

/// The slope of a recorded ride (B-396): its line on the map and its elevation chart in the steps of
/// `RouteSlope`, with the same smoothing and the same grade over 100 m as a planned tour.
public struct RideSlope: Sendable, Equatable {
    /// A piece of the elevation chart in one step. Neighbouring pieces of one `segment` share a
    /// point, so the line has no gap.
    public struct Piece: Sendable, Equatable, Identifiable {
        public var id: Int
        /// The segment of the chart points (`ChartPoint.segment`).
        public var segment: Int
        /// `nil` where there is no grade, e.g. on a very short ride.
        public var band: RouteSlope.Band?
        public var points: [ChartPoint]
    }

    /// The route in pieces of one step each, broken at pauses like the route by height.
    public let stretches: [RouteSlope.Stretch]
    /// The smoothed heights over the distance, for the grade.
    private let smoothed: RideTrack

    public init(samples: [RideSample]) {
        var samples = samples.sorted { $0.time < $1.time }
        let measured = samples.indices.filter { samples[$0].altitude != nil && samples[$0].distance != nil }
        let heights = RouteSlope.smoothed(measured.compactMap { samples[$0].altitude })
        for (index, height) in zip(measured, heights) { samples[index].altitude = height }
        let smoothed = RideTrack(samples: samples)
        self.smoothed = smoothed
        stretches = RideMotion.stretches(samples, maxGap: RouteElevation.maxGap) { sample -> RouteSlope.Band? in
            guard sample.altitude != nil, let distance = sample.distance else { return nil }
            return smoothed.grade(atDistanceKm: distance / 1000).map(RouteSlope.Band.init(grade:))
        }
    }

    /// The same from the route the iPhone draws, with a point every few metres; the segments stay
    /// apart. For a ride without its time series, such as the sample ride.
    public init(route: RideExchange.Route) {
        var samples: [RideSample] = []
        var time = 0.0
        for segment in route.segments {
            for index in segment.latitude.indices where index < segment.longitude.count {
                samples.append(RideSample(time: time, latitude: segment.latitude[index],
                                          longitude: segment.longitude[index],
                                          altitude: index < segment.altitude.count ? segment.altitude[index] : nil,
                                          distance: index < segment.distance.count ? segment.distance[index] : nil))
                time += 1
            }
            // A gap longer than a pause, so the next segment starts a new piece.
            time += RouteElevation.maxGap * 2
        }
        self.init(samples: samples)
    }

    /// `true` when the ride can be coloured by slope somewhere.
    public var hasSlope: Bool { stretches.contains { $0.band != nil } }

    /// The grade in percent around a distance, from the smoothed heights; `nil` without height.
    public func grade(atDistanceKm km: Double) -> Double? {
        smoothed.grade(atDistanceKm: km)
    }

    /// The elevation profile of a route in pieces of one step each, from the route's own points,
    /// for a ride without chart points.
    public func pieces(of route: RideExchange.Route) -> [Piece] {
        var points: [ChartPoint] = []
        for (index, segment) in route.segments.enumerated() {
            for (distance, altitude) in zip(segment.distance, segment.altitude) {
                points.append(ChartPoint(id: points.count, distanceKm: distance / 1000, segment: index, altitude: altitude))
            }
        }
        return pieces(of: points)
    }

    /// The points of the elevation chart in pieces of one step each, each stretch between two points
    /// by the grade in its middle, so the chart has the colour of the map there. Points without a
    /// height and the breaks between segments leave a gap.
    public func pieces(of points: [ChartPoint]) -> [Piece] {
        var result: [Piece] = []
        for (a, b) in zip(points, points.dropFirst()) {
            guard a.segment == b.segment, a.altitude != nil, b.altitude != nil else { continue }
            let band = grade(atDistanceKm: (a.distanceKm + b.distanceKm) / 2).map(RouteSlope.Band.init(grade:))
            if let last = result.indices.last, result[last].band == band, result[last].points.last == a {
                result[last].points.append(b)
            } else {
                result.append(Piece(id: result.count, segment: a.segment, band: band, points: [a, b]))
            }
        }
        return result
    }
}
