import Foundation

/// A planned tour against the ride that followed it (B-409, design “A” of B-402): how much of the
/// ride stayed on the tour, where it left the line, and which parts of the tour were not ridden.
///
/// Both lines are laid out as points every `step` metres in a flat frame around the start of the
/// tour. A ridden point is “on the tour” when the nearest point of the tour is at most
/// `tolerance` metres away. A run of points off the tour counts as a deviation from
/// `minimumStretch` metres on; shorter runs (a crossing, GPS noise) stay part of the tour. A tour
/// stretch that no ridden point comes near is “not ridden” from the same length on.
///
/// A deviation that joins the tour again is a *detour* when the ride was longer than the tour
/// stretch it replaces and a *shortcut* when it was shorter. The stretch replaced is read from the
/// distance along the tour at the two places where the ride left and rejoined; on a loop (start and
/// end of the tour at one place) the shorter way round counts, since the ride may be placed at either
/// end. Where a tour runs over itself the nearest place may be the wrong one, which is accepted. Distances use the
/// nearest point, so they are up to a few metres too long next to the line.
public struct TourComparison: Sendable, Equatable {
    /// One stretch where the ride left the tour.
    public struct Deviation: Sendable, Equatable, Identifiable {
        public enum Kind: Sendable, Equatable {
            /// Left the tour and came back; the ride was at least as long as the tour stretch.
            case detour
            /// Left the tour and came back; the ride was shorter than the tour stretch.
            case shortcut
            /// Never came back: the ride began or ended off the tour (or the track has a gap).
            case open
        }

        public var id: Int
        public var kind: Kind
        /// Metres along the ride (without the gaps between its parts) where it left the tour.
        public var startMetres: Double
        /// Metres ridden off the tour.
        public var riddenLength: Double
        /// Metres of the tour the stretch replaces; `nil` for `.open`.
        public var plannedLength: Double?
        /// The ridden stretch, for the map.
        public var points: [RoutePoint]

        /// Ridden minus planned, in metres; positive for a detour. `nil` for `.open`.
        public var difference: Double? { plannedLength.map { riddenLength - $0 } }
    }

    /// A stretch of the tour that no part of the ride came near.
    public struct NotRidden: Sendable, Equatable, Identifiable {
        public var id: Int
        /// Metres from the start of the tour.
        public var fromMetres: Double
        public var toMetres: Double
        /// `true` when the stretch reaches the end of the tour (a tour not ridden to the end).
        public var reachesEnd: Bool
        public var length: Double { toMetres - fromMetres }
    }

    /// Spacing of the points laid along the lines, in metres.
    public static let step = 10.0
    /// How far from the tour a ridden point still belongs to it, in metres. Wider than a cycle path
    /// next to a road, narrower than the next street.
    public static let tolerance = 30.0
    /// The shortest stretch that counts as a deviation or as not ridden, in metres.
    public static let minimumStretch = 100.0

    /// Metres along the planned tour.
    public let plannedLength: Double
    /// Metres along the ride, without the gaps between its parts.
    public let riddenLength: Double
    /// Share of the ride within `tolerance` of the tour, 0…1.
    public let onTourShare: Double
    /// In ride order.
    public let deviations: [Deviation]
    /// In tour order.
    public let notRidden: [NotRidden]

    /// `nil` for a tour or a ride without a line (fewer than two points, or shorter than a step).
    public init?(tour: [PlannedTour.Point], ride: OverviewRoute,
                 tolerance: Double = Self.tolerance, minimumStretch: Double = Self.minimumStretch) {
        guard tour.count >= 2, let origin = tour.first else { return nil }
        let frame = Frame(latitude: origin.latitude, longitude: origin.longitude)
        let planned = Self.lay([tour.map { frame.point(latitude: $0.latitude, longitude: $0.longitude) }])
        let ridden = Self.lay(ride.segments.map { $0.map { frame.point(latitude: $0.latitude, longitude: $0.longitude) } })
        guard let plannedLength = planned.along.last, plannedLength >= Self.step,
              let riddenLength = ridden.along.last, riddenLength >= Self.step else { return nil }

        let tourGrid = SampleGrid(planned.points)
        let rideGrid = SampleGrid(ridden.points)
        // For every ridden point: the nearest point of the tour within the tolerance, if any.
        let near: [Int?] = ridden.points.map { point in
            guard let hit = tourGrid.nearest(to: point), hit.distance <= tolerance else { return nil }
            return hit.index
        }

        self.plannedLength = plannedLength
        self.riddenLength = riddenLength

        // Share of the ride on the tour: the length of the steps between points that are on it.
        var onLength = 0.0
        for index in ridden.points.indices.dropFirst() where ridden.segment[index] == ridden.segment[index - 1] {
            if near[index] != nil || near[index - 1] != nil {
                onLength += ridden.along[index] - ridden.along[index - 1]
            }
        }
        onTourShare = min(1, onLength / riddenLength)

        // A loop: the tour ends where it began, so a ride near that place may be placed at either end.
        let closed: Bool = {
            guard let first = planned.points.first, let last = planned.points.last else { return false }
            return hypot(first.x - last.x, first.y - last.y) <= 2 * tolerance
        }()

        // Deviations: runs of ridden points off the tour, inside one part of the ride.
        var found: [Deviation] = []
        var index = 0
        let count = ridden.points.count
        while index < count {
            guard near[index] == nil else { index += 1; continue }
            let first = index
            while index + 1 < count, near[index + 1] == nil, ridden.segment[index + 1] == ridden.segment[first] { index += 1 }
            let last = index
            index += 1
            let length = ridden.along[last] - ridden.along[first] + Self.step
            guard length >= minimumStretch else { continue }
            let before = first > 0 && ridden.segment[first - 1] == ridden.segment[first] ? near[first - 1] : nil
            let after = last + 1 < count && ridden.segment[last + 1] == ridden.segment[last] ? near[last + 1] : nil
            let kind: Deviation.Kind
            let replaced: Double?
            if let before, let after {
                var tourStretch = abs(planned.along[after] - planned.along[before])
                // On a loop the start and the end of the tour are one place: the stretch is the shorter way round.
                if closed { tourStretch = min(tourStretch, plannedLength - tourStretch) }
                replaced = tourStretch
                kind = length >= tourStretch ? .detour : .shortcut
            } else {
                replaced = nil
                kind = .open
            }
            let from = max(0, first - 1), to = min(count - 1, last + 1)
            found.append(Deviation(id: found.count, kind: kind, startMetres: ridden.along[first], riddenLength: length,
                                   plannedLength: replaced,
                                   points: (from...to).map { frame.coordinate(of: ridden.points[$0]) }))
        }
        deviations = found

        // Tour stretches no ridden point comes near.
        var missed: [NotRidden] = []
        var cursor = 0
        let planCount = planned.points.count
        func covered(_ index: Int) -> Bool {
            if let hit = rideGrid.nearest(to: planned.points[index]) { hit.distance <= tolerance } else { false }
        }
        while cursor < planCount {
            guard !covered(cursor) else { cursor += 1; continue }
            let first = cursor
            while cursor + 1 < planCount, !covered(cursor + 1) { cursor += 1 }
            let last = cursor
            cursor += 1
            let reachesEnd = last == planCount - 1
            let from = planned.along[first], to = planned.along[last] + (reachesEnd ? 0 : Self.step)
            if to - from >= minimumStretch {
                missed.append(NotRidden(id: missed.count, fromMetres: from, toMetres: to, reachesEnd: reachesEnd))
            }
        }
        notRidden = missed
    }

    /// Metres ridden off the tour, in all deviations.
    public var offTourLength: Double { deviations.reduce(0) { $0 + $1.riddenLength } }

    /// Metres of the tour that were not ridden.
    public var notRiddenLength: Double { notRidden.reduce(0) { $0 + $1.length } }

    /// `true` when the ride followed the tour without a deviation or a missed stretch.
    public var followedTour: Bool { deviations.isEmpty && notRidden.isEmpty }

    // MARK: - Geometry

    struct P { var x: Double, y: Double }

    /// Flat metres east and north of a point; good enough for the length of a tour.
    private struct Frame {
        let latitude: Double, longitude: Double, cosine: Double
        init(latitude: Double, longitude: Double) {
            self.latitude = latitude
            self.longitude = longitude
            cosine = max(0.01, cos(latitude * .pi / 180))
        }
        func point(latitude lat: Double, longitude lon: Double) -> P {
            P(x: (lon - longitude) * cosine * 111_320, y: (lat - latitude) * 110_540)
        }
        func coordinate(of p: P) -> RoutePoint {
            RoutePoint(latitude: latitude + p.y / 110_540, longitude: longitude + p.x / (cosine * 111_320))
        }
    }

    /// Points every `step` metres along the parts of a line, with the part of each point and its
    /// distance along the line. The ends of a part are always points. Parts are not joined, so the
    /// distance does not count the gaps between them.
    private struct Laid {
        var points: [P] = []
        var segment: [Int] = []
        var along: [Double] = []
    }

    private static func lay(_ parts: [[P]]) -> Laid {
        var laid = Laid()
        var total = 0.0
        for (number, part) in parts.enumerated() {
            guard var previous = part.first else { continue }
            func add(_ p: P, along: Double) {
                laid.points.append(p)
                laid.segment.append(number)
                laid.along.append(along)
            }
            add(previous, along: total)
            var carried = 0.0 // metres since the last point laid
            for next in part.dropFirst() {
                let length = hypot(next.x - previous.x, next.y - previous.y)
                var at = step - carried
                while at <= length {
                    let f = at / length
                    add(P(x: previous.x + (next.x - previous.x) * f, y: previous.y + (next.y - previous.y) * f),
                        along: total + at)
                    at += step
                }
                carried = length - (at - step)
                total += length
                previous = next
            }
            // The end of the part, unless a point lies (almost) on it already.
            if carried > 1 { add(previous, along: total) }
        }
        return laid
    }

    /// Points in cells of 50 m, for the nearest point within about 50 m.
    private struct SampleGrid {
        static let cell = 50.0
        let points: [P]
        let cells: [Int64: [Int32]]

        init(_ points: [P]) {
            self.points = points
            var cells: [Int64: [Int32]] = [:]
            for (index, p) in points.enumerated() { cells[Self.key(p.x, p.y), default: []].append(Int32(index)) }
            self.cells = cells
        }

        static func key(_ x: Double, _ y: Double) -> Int64 {
            key(Int64((x / cell).rounded(.down)), Int64((y / cell).rounded(.down)))
        }

        static func key(_ cx: Int64, _ cy: Int64) -> Int64 { (cx << 32) ^ (cy & 0xFFFF_FFFF) }

        /// The nearest point in the nine cells around `p`; `nil` if those cells are empty.
        func nearest(to p: P) -> (index: Int, distance: Double)? {
            let cx = Int64((p.x / Self.cell).rounded(.down)), cy = Int64((p.y / Self.cell).rounded(.down))
            var best: (index: Int, squared: Double)?
            for dx in -1...1 {
                for dy in -1...1 {
                    guard let list = cells[Self.key(cx + Int64(dx), cy + Int64(dy))] else { continue }
                    for slot in list {
                        let q = points[Int(slot)]
                        let squared = (q.x - p.x) * (q.x - p.x) + (q.y - p.y) * (q.y - p.y)
                        if best == nil || squared < best!.squared { best = (Int(slot), squared) }
                    }
                }
            }
            return best.map { ($0.index, $0.squared.squareRoot()) }
        }
    }
}
