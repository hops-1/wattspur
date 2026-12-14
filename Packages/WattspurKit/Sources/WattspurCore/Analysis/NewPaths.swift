import Foundation

/// "New paths" (B-115, part of IDEA-12): how much of a ride ran where no earlier
/// ride had been. Measured on a fixed grid of 50 m cells (Requirements 10.11).
public enum NewPaths {
    /// A ride as the grid sees it. Parts of a merged ride come one by one, each
    /// with its own start; the app adds up a merged ride from its parts.
    public struct Input: Sendable {
        public var id: UUID
        public var startDate: Date
        public var route: OverviewRoute

        public init(id: UUID, startDate: Date, route: OverviewRoute) {
            self.id = id
            self.startDate = startDate
            self.route = route
        }
    }

    public struct Result: Sendable, Equatable {
        /// Length of the overview route in metres.
        public var routeLength: Double
        /// Metres of it on new paths.
        public var newLength: Double
        /// The new stretches, to draw them stronger on the ride's map.
        public var stretches: [[RoutePoint]]

        public init(routeLength: Double, newLength: Double, stretches: [[RoutePoint]]) {
            self.routeLength = routeLength
            self.newLength = newLength
            self.stretches = stretches
        }

        /// A merged ride adds up its parts, each measured against the rides before it; `nil` when
        /// no part has a result.
        public static func merged(_ parts: [Result?]) -> Result? {
            let found = parts.compactMap { $0 }
            guard !found.isEmpty else { return nil }
            return Result(routeLength: found.reduce(0) { $0 + $1.routeLength },
                          newLength: found.reduce(0) { $0 + $1.newLength },
                          stretches: found.flatMap(\.stretches))
        }

        /// 0…1; 0 for a route without length.
        public var share: Double { routeLength > 0 ? min(1, newLength / routeLength) : 0 }
    }

    public static let cellSize = 50.0
    /// A point closer than this to a ridden cell counts as known, so GPS noise
    /// along a road on a cell border does not make the same road look new.
    public static let slack = 10.0
    /// Distance between the points checked along the route.
    static let step = 10.0

    /// Goes through the rides from the oldest to the newest; each ride's cells
    /// become known only after the ride, so riding out and back on a new road
    /// counts both ways as new.
    public static func compute(_ rides: [Input]) -> [UUID: Result] {
        var known = Set<Cell>()
        var results: [UUID: Result] = [:]
        for ride in rides.sorted(by: { $0.startDate < $1.startDate }) {
            var ridden = Set<Cell>()
            results[ride.id] = measure(ride.route, against: known) { ridden.insert($0) }
            known.formUnion(ridden)
        }
        return results
    }

    /// Only the `targets` among the rides, with the same results as `compute` but far less memory,
    /// for the iPhone, which shows one ride at a time (B-422): only cells near the targets are kept,
    /// and nothing is measured for the other rides.
    public static func compute(_ rides: [Input], only targets: Set<UUID>) -> [UUID: Result] {
        let areas = rides.filter { targets.contains($0.id) }.compactMap { Area(of: $0.route) }
        var open = rides.filter { targets.contains($0.id) }.count
        var known = Set<Cell>()
        var results: [UUID: Result] = [:]
        for ride in rides.sorted(by: { $0.startDate < $1.startDate }) {
            guard open > 0 else { break }
            if targets.contains(ride.id) {
                open -= 1
                var ridden = Set<Cell>()
                results[ride.id] = measure(ride.route, against: known) { ridden.insert($0) }
                known.formUnion(ridden)
            } else {
                for segment in ride.route.segments {
                    for (a, b) in zip(segment, segment.dropFirst()) where areas.contains(where: { $0.touches(a, b) }) {
                        forEachStep(a, b) { _, _, middle in known.insert(cell(of: middle)) }
                    }
                }
            }
        }
        return results
    }

    /// Measures one route against the cells known before it and reports the cells it rode.
    private static func measure(_ route: OverviewRoute, against known: Set<Cell>, ride: (Cell) -> Void) -> Result {
        var result = Result(routeLength: 0, newLength: 0, stretches: [])
        for segment in route.segments {
            var stretch: [RoutePoint] = []
            func closeStretch() {
                if stretch.count > 1 { result.stretches.append(stretch) }
                stretch = []
            }
            for (a, b) in zip(segment, segment.dropFirst()) {
                let length = distance(a, b)
                result.routeLength += length
                let share = length / Double(stepCount(length))
                forEachStep(a, b) { from, to, middle in
                    ride(cell(of: middle))
                    if isKnown(middle, in: known) {
                        closeStretch()
                    } else {
                        result.newLength += share
                        if stretch.isEmpty { stretch.append(from) }
                        stretch.append(to)
                    }
                }
            }
            closeStretch()
        }
        return result
    }

    private static func stepCount(_ length: Double) -> Int { max(1, Int((length / step).rounded(.up))) }

    /// The pieces of at most `step` metres between two points of a route: start, end and middle.
    private static func forEachStep(_ a: RoutePoint, _ b: RoutePoint,
                                    _ body: (RoutePoint, RoutePoint, RoutePoint) -> Void) {
        let steps = stepCount(distance(a, b))
        for i in 0..<steps {
            body(interpolate(a, b, Double(i) / Double(steps)), interpolate(a, b, Double(i + 1) / Double(steps)),
                 interpolate(a, b, (Double(i) + 0.5) / Double(steps)))
        }
    }

    /// The box around a route with a margin of two cells, so every cell that can decide about it
    /// lies inside.
    private struct Area {
        var south, north, west, east: Double

        init?(of route: OverviewRoute) {
            let points = route.segments.joined()
            guard let first = points.first else { return nil }
            (south, north, west, east) = (first.latitude, first.latitude, first.longitude, first.longitude)
            for p in points {
                south = min(south, p.latitude); north = max(north, p.latitude)
                west = min(west, p.longitude); east = max(east, p.longitude)
            }
            let margin = 2 * NewPaths.cellSize / NewPaths.metresPerDegree
            let sideways = margin / max(0.01, cos(max(abs(south), abs(north)) * .pi / 180))
            south -= margin; north += margin
            west -= sideways; east += sideways
        }

        /// Whether the line between two points can cross the box.
        func touches(_ a: RoutePoint, _ b: RoutePoint) -> Bool {
            max(a.latitude, b.latitude) >= south && min(a.latitude, b.latitude) <= north
                && max(a.longitude, b.longitude) >= west && min(a.longitude, b.longitude) <= east
        }
    }

    // MARK: - Grid

    struct Cell: Hashable {
        var row: Int
        var column: Int
    }

    private static let metresPerDegree = RouteSimplifier.LocalPlane.earthRadius * .pi / 180

    /// Rows are 50 m high everywhere; within a row the cells are 50 m wide at
    /// the row's middle latitude, so the grid is the same for every ride.
    static func cell(of p: RoutePoint) -> Cell {
        let rowHeight = cellSize / metresPerDegree
        let row = Int((p.latitude / rowHeight).rounded(.down))
        let middle = (Double(row) + 0.5) * rowHeight * .pi / 180
        let columnWidth = cellSize / (metresPerDegree * max(0.01, cos(middle)))
        return Cell(row: row, column: Int((p.longitude / columnWidth).rounded(.down)))
    }

    private static func isKnown(_ p: RoutePoint, in known: Set<Cell>) -> Bool {
        guard !known.isEmpty else { return false }
        let dLat = slack / metresPerDegree
        let dLon = slack / (metresPerDegree * max(0.01, cos(p.latitude * .pi / 180)))
        return [(0.0, 0.0), (dLat, 0), (-dLat, 0), (0, dLon), (0, -dLon)].contains { offset in
            known.contains(cell(of: RoutePoint(latitude: p.latitude + offset.0, longitude: p.longitude + offset.1)))
        }
    }

    private static func distance(_ a: RoutePoint, _ b: RoutePoint) -> Double {
        let plane = RouteSimplifier.LocalPlane(origin: a)
        let p = plane.project(b)
        return hypot(p.x, p.y)
    }

    private static func interpolate(_ a: RoutePoint, _ b: RoutePoint, _ t: Double) -> RoutePoint {
        RoutePoint(latitude: a.latitude + (b.latitude - a.latitude) * t,
                   longitude: a.longitude + (b.longitude - a.longitude) * t)
    }
}

