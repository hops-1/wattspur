import Foundation

/// When to search for the way back again while the ride is off the tour (B-415). The app feeds it
/// every position, runs the search off the main thread when asked and hands the result back; without
/// a path the screen shows only the arrow and the distance (`RouteGuidance.Back`).
public struct WayBackTracker: Sendable, Equatable {
    /// Further than this from the path, in metres, it is searched anew.
    public static let strayDistance = 30.0
    /// After a search without a result, the next one needs this many metres of riding.
    public static let retryDistance = 30.0

    public private(set) var path: WayBack.Path?
    /// The search that is running, if one is.
    private var waiting: Int?
    private var searches = 0
    private var searchedAt: PlannedTour.Point?

    public init() {}

    /// Forgets the path and any search under way, e.g. as the navigation ends or the ways change.
    public mutating func reset() {
        (path, waiting, searchedAt) = (nil, nil, nil)
    }

    /// Takes a position. A number means: search from here and hand the result to `found` with it.
    public mutating func update(position: PlannedTour.Point, isOff: Bool) -> Int? {
        guard isOff else {
            reset()
            return nil
        }
        guard waiting == nil else { return nil }
        if let path {
            guard Self.nearest(position, on: path.points).metres > Self.strayDistance else { return nil }
        } else if let searchedAt,
                  GPXGeo.distance(searchedAt.latitude, searchedAt.longitude, position.latitude, position.longitude)
                      < Self.retryDistance {
            return nil
        }
        searches += 1
        waiting = searches
        searchedAt = position
        return searches
    }

    /// The result of a search; one that is no longer wanted is dropped.
    public mutating func found(_ result: WayBack.Path?, for search: Int) {
        guard search == waiting else { return }
        waiting = nil
        path = result
    }

    /// What is left of the path from a position on or near it.
    public func rest(from position: PlannedTour.Point) -> (points: [PlannedTour.Point], metres: Double)? {
        guard let path else { return nil }
        let place = Self.nearest(position, on: path.points)
        let points = [place.point] + path.points.dropFirst(place.segment + 1)
        return (points, WayBack.length(points))
    }

    /// The place of a line nearest to a position, the segment it lies on and how far it is.
    private static func nearest(_ position: PlannedTour.Point, on line: [PlannedTour.Point])
        -> (point: PlannedTour.Point, segment: Int, metres: Double) {
        let cosine = cos(position.latitude * .pi / 180)
        var best = (point: line.first ?? position, segment: 0, metres: Double.infinity)
        for index in 0..<max(0, line.count - 1) {
            let a = line[index], b = line[index + 1]
            let ax = (a.longitude - position.longitude) * cosine, ay = a.latitude - position.latitude
            let dx = (b.longitude - a.longitude) * cosine, dy = b.latitude - a.latitude
            let squared = dx * dx + dy * dy
            let share = squared > 0 ? min(max(-(ax * dx + ay * dy) / squared, 0), 1) : 0
            let metres = hypot(ax + share * dx, ay + share * dy) * 111_195
            if metres < best.metres {
                let point = PlannedTour.Point(latitude: a.latitude + (b.latitude - a.latitude) * share,
                                              longitude: a.longitude + (b.longitude - a.longitude) * share)
                best = (point, index, metres)
            }
        }
        return best
    }
}
