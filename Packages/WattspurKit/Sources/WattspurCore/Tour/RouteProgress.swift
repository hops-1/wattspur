import Foundation

/// Where a ride is on the line of a planned tour (B-375): how far along, how far from it and whether
/// the rider left it. Feed it the positions of the recording one after the other; replaying the
/// positions of a continued recording (B-383) brings it back to the same place.
///
/// The rules:
/// - The line is searched forward only, from the place reached to a little ahead, and the first
///   fitting place wins. So a loop does not end where it starts, and a stretch ridden twice or a
///   path close by does not make the position jump.
/// - Off the line from `offRouteDistance` metres, back on it within `onRouteDistance`.
/// - To join the tour, also in its middle, the whole line is searched. The same happens off the
///   line, for a shortcut that comes back far ahead. Such a place counts once `confirmDistance`
///   metres were ridden along it in the direction of the tour, so crossing it moves nothing. Places
///   ahead go first; one behind is taken only so a wrong place cannot hold the ride for good.
/// - While joining, the earliest fitting place is shown until another one proves to be the one
///   ridden, e.g. the way back of a stretch used in both directions.
public struct RouteProgress: Sendable, Equatable {
    public enum State: Sendable, Equatable {
        /// Not on the line yet.
        case approaching
        case onRoute
        /// Was on the line and left it.
        case offRoute
    }

    /// From this far from the line the ride has left it, in metres.
    public static let offRouteDistance = 40.0
    /// This close to the line the ride is on it again, or joins it.
    public static let onRouteDistance = 25.0
    /// Metres searched ahead at least; more after a long way since the position before.
    static let minimumAhead = 150.0
    /// Metres behind the place reached that still count, for a position that wanders back.
    static let backSlack = 30.0
    /// Once the line leads this much further away again, behind a fitting place, what follows is
    /// another pass and is not searched.
    static let passMargin = 15.0
    /// Metres to ride along a place found on the whole line before it counts.
    static let confirmDistance = 60.0
    /// While joining: how many metres more another place needs to be shown instead of the earliest.
    static let preferLead = 25.0
    /// Places closer together than this along the line are the same one.
    static let samePlace = 100.0

    public private(set) var state = State.approaching
    /// Metres along the line to the place reached; `nil` while approaching. Off the line it stays
    /// where the line was left.
    public private(set) var distanceAlong: Double?
    /// Metres from the last position to the line: on it to the place matched, off it to the nearest
    /// place still ahead, approaching to the nearest place at all. `nil` before the first position.
    public private(set) var distanceFromRoute: Double?

    /// Metres along the line to the nearest place still ahead while off or not yet on the line (the
    /// way back, B-378); `nil` on it and before the first position.
    public private(set) var nearestAlong: Double?

    /// The last position that was fed in.
    public var position: PlannedTour.Point? { previous }

    private let points: [PlannedTour.Point]
    /// Metres from the start to each point.
    private let distances: [Double]
    /// The place that counts, in metres along the line; `nil` until the tour was joined for sure.
    private var reached: Double?
    /// Left the line after `reached`.
    private var isLost = false
    /// Places that might be the one ridden, in the order of the line.
    private var candidates: [Candidate] = []
    private var previous: PlannedTour.Point?

    public init(points: [PlannedTour.Point]) {
        self.points = points
        distances = PlannedTour.distances(of: points)
    }

    /// Metres along the whole line.
    public var length: Double { distances.last ?? 0 }

    /// Metres still to ride; the whole line while approaching.
    public var remaining: Double { length - (distanceAlong ?? 0) }

    /// `true` once the ride surely joined the line; before that `distanceAlong` is only the likeliest
    /// place.
    var isSure: Bool { reached != nil }

    /// Takes the next position of the ride.
    public mutating func update(latitude: Double, longitude: Double) {
        guard points.count > 1, latitude.isFinite, longitude.isFinite else { return }
        let position = PlannedTour.Point(latitude: latitude, longitude: longitude)
        let moved = previous.map { GPXGeo.distance($0.latitude, $0.longitude, latitude, longitude) } ?? 0
        previous = position
        // Twice the straight way since the position before, so a gap in a tunnel is bridged too.
        let ahead = max(Self.minimumAhead, 2 * moved + 50)

        if let reached {
            let match = isLost
                ? fit(position, after: reached, ahead: Self.minimumAhead, within: Self.onRouteDistance)
                : fit(position, after: reached, ahead: ahead, within: Self.offRouteDistance)
            if let match {
                arrive(at: max(reached, match.along), metres: match.metres)
                return
            }
            isLost = true
        }

        follow(position, moved: moved, ahead: ahead)
        if let sure = confirmed() {
            arrive(at: sure.along, metres: sure.metres)
        } else if reached == nil, let likely = preferred() {
            state = .onRoute
            distanceAlong = likely.along
            distanceFromRoute = likely.metres
            nearestAlong = nil
        } else {
            state = reached == nil ? .approaching : .offRoute
            distanceAlong = reached
            let from = max(0, (reached ?? 0) - Self.backSlack)
            let back = nearest(position, from: from, to: length)
            distanceFromRoute = back?.metres
            nearestAlong = back?.along
        }
    }

    /// The point of the line at `distanceAlong`, without height; `nil` while approaching.
    public var placeOnRoute: PlannedTour.Point? {
        distanceAlong.flatMap(point(at:))
    }

    /// The point of the line at a distance along it, without height.
    public func point(at along: Double) -> PlannedTour.Point? {
        guard points.count > 1 else { return nil }
        let index = segment(at: along)
        let a = points[index], b = points[index + 1]
        let span = distances[index + 1] - distances[index]
        let share = span > 0 ? min(max((along - distances[index]) / span, 0), 1) : 0
        return PlannedTour.Point(latitude: a.latitude + (b.latitude - a.latitude) * share,
                                 longitude: a.longitude + (b.longitude - a.longitude) * share)
    }

    private mutating func arrive(at along: Double, metres: Double) {
        reached = along
        isLost = false
        candidates = []
        nearestAlong = nil
        state = .onRoute
        distanceAlong = along
        distanceFromRoute = metres
    }

    // MARK: - Places that might be the one ridden

    private struct Candidate: Sendable, Equatable {
        var along: Double
        /// Metres ridden along the line since the place was found.
        var ridden: Double
        /// Metres from the last position.
        var metres: Double
    }

    /// Moves the candidates on, drops those the ride left and adds the places now close by.
    private mutating func follow(_ position: PlannedTour.Point, moved: Double, ahead: Double) {
        var next: [Candidate] = candidates.compactMap { candidate in
            guard let match = fit(position, after: candidate.along, ahead: ahead, within: Self.offRouteDistance) else {
                return nil
            }
            let along = max(candidate.along, match.along)
            // Never more than the ride itself moved: cutting across bends is not riding along them.
            return Candidate(along: along, ridden: candidate.ridden + min(along - candidate.along, moved),
                             metres: match.metres)
        }
        for place in places(position, within: Self.onRouteDistance)
        where !next.contains(where: { abs($0.along - place.along) <= Self.samePlace }) {
            next.append(Candidate(along: place.along, ridden: 0, metres: place.metres))
        }
        candidates = next.sorted { $0.along < $1.along }
    }

    /// The candidate ridden far enough: the first one ahead of the place reached, else the first.
    private func confirmed() -> Candidate? {
        let sure = candidates.filter { $0.ridden >= Self.confirmDistance }
        return sure.first { $0.along >= (reached ?? 0) } ?? sure.first
    }

    /// While joining: the earliest candidate, unless another one was clearly ridden further.
    private func preferred() -> Candidate? {
        guard let first = candidates.first else { return nil }
        var furthest = first
        for candidate in candidates where candidate.ridden > furthest.ridden { furthest = candidate }
        return furthest.ridden > first.ridden + Self.preferLead ? furthest : first
    }

    // MARK: - Searching the line

    /// A place on the line and how far a position is from it.
    private struct Match {
        var along: Double
        var metres: Double
    }

    /// The place a ride at `along` has come to: the first fitting one ahead, else one just behind.
    private func fit(_ position: PlannedTour.Point, after along: Double, ahead: Double, within radius: Double) -> Match? {
        var best: Match?
        walk(position, from: along, to: along + ahead) { match, end in
            if match.metres <= radius, match.metres < best?.metres ?? .infinity { best = match }
            guard let best else { return true }
            return end <= best.metres + Self.passMargin
        }
        if let best { return best }
        let behind = nearest(position, from: along - Self.backSlack, to: along)
        return behind.flatMap { $0.metres <= radius ? $0 : nil }
    }

    /// The nearest place between two distances along the line.
    private func nearest(_ position: PlannedTour.Point, from: Double, to: Double) -> Match? {
        var best: Match?
        walk(position, from: from, to: to) { match, _ in
            if match.metres < best?.metres ?? .infinity { best = match }
            return true
        }
        return best
    }

    /// Every stretch of the whole line within `radius` of the position, each with its nearest place.
    private func places(_ position: PlannedTour.Point, within radius: Double) -> [Match] {
        var result: [Match] = []
        var open: Match?
        walk(position, from: 0, to: length) { match, end in
            if match.metres <= radius, match.metres < open?.metres ?? .infinity { open = match }
            // The stretch is over where the line leads out of the radius, also within one segment.
            if end > radius, let place = open {
                result.append(place)
                open = nil
            }
            return true
        }
        if let open { result.append(open) }
        return result
    }

    /// The segment that holds a distance along the line.
    private func segment(at along: Double) -> Int {
        var low = 0, high = points.count - 2
        while low < high {
            let mid = (low + high) / 2
            if distances[mid + 1] < along { low = mid + 1 } else { high = mid }
        }
        return low
    }

    /// Goes through the segments between two distances along the line, each cut to that range, with
    /// its nearest place and the distance of its far end; stops when `body` returns `false`.
    private func walk(_ position: PlannedTour.Point, from: Double, to: Double,
                      _ body: (_ nearest: Match, _ end: Double) -> Bool) {
        // Flat coordinates around the position, in metres, as in `PlannedTourTrack`.
        let metresPerDegree = 111_320.0
        let cosine = cos(position.latitude * .pi / 180)
        func flat(_ point: PlannedTour.Point) -> (x: Double, y: Double) {
            ((point.longitude - position.longitude) * metresPerDegree * cosine,
             (point.latitude - position.latitude) * metresPerDegree)
        }
        for index in segment(at: from)..<(points.count - 1) {
            let start = distances[index], span = distances[index + 1] - start
            if start > to { break }
            let first = span > 0 ? min(max((from - start) / span, 0), 1) : 0
            let last = span > 0 ? min(max((to - start) / span, 0), 1) : 1
            let a = flat(points[index]), b = flat(points[index + 1])
            let dx = b.x - a.x, dy = b.y - a.y
            let squared = dx * dx + dy * dy
            // How far along the segment the foot of the perpendicular lies, within the range.
            let foot = squared > 0 ? -(a.x * dx + a.y * dy) / squared : 0
            let share = min(max(foot, first), last)
            let match = Match(along: start + span * share, metres: hypot(a.x + share * dx, a.y + share * dy))
            if !body(match, hypot(a.x + last * dx, a.y + last * dy)) { break }
        }
    }
}
