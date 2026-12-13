import Foundation

/// What the navigation of a recording shows while it follows a planned tour (B-375): the place on
/// the line (`RouteProgress`), the turn hints (`TurnInstructions`), what is left to ride and climb,
/// and whether the destination was reached. Feed it the positions the recording keeps, one after the
/// other; replaying the positions of a continued recording (B-383) brings it back to the same state.
///
/// Building it works out the turns of the whole tour, so the app does that off the main thread.
public struct RouteGuidance: Sendable, Equatable {
    /// A turn ahead.
    public struct Hint: Sendable, Equatable, Hashable, Codable {
        public var kind: TurnInstructions.Turn.Kind
        public var direction: TurnInstructions.Turn.Direction

        public init(kind: TurnInstructions.Turn.Kind, direction: TurnInstructions.Turn.Direction) {
            self.kind = kind
            self.direction = direction
        }

        init(_ turn: TurnInstructions.Turn) { self.init(kind: turn.kind, direction: turn.direction) }
    }

    /// The next turn.
    public struct Next: Sendable, Equatable {
        /// Metres along the line to where it starts; 0 once it has started.
        public var metres: Double
        public var hint: Hint
        /// The turn right behind it, when it starts at most `thenDistance` metres after the shown one
        /// ends: shown small as “then”.
        public var then: Hint?

        public init(metres: Double, hint: Hint, then: Hint? = nil) {
            self.metres = metres
            self.hint = hint
            self.then = then
        }
    }

    public enum Stage: Sendable, Equatable {
        /// Not on the line yet: how far it is, `nil` before the first position.
        case approaching(metresToRoute: Double?)
        /// On the line, with the next turn if one is left.
        case onRoute(Next?)
        /// Left the line: how far it is.
        case offRoute(metresToRoute: Double?)
        /// The destination was reached; stays like that.
        case arrived

        var isOff: Bool {
            if case .offRoute = self { true } else { false }
        }
    }

    /// The way back to the line while the ride is off it (B-378, design “B” of B-402): the nearest
    /// place of the line still ahead, as the crow flies.
    public struct Back: Sendable, Equatable {
        /// Degrees clockwise from north, 0 ..< 360.
        public var bearing: Double
        /// Metres as the crow flies, as the screen shows them.
        public var metres: Int
        public var target: PlannedTour.Point

        public var compass: Compass { Compass(bearing: bearing) }
    }

    /// What the screen shows after a position.
    public struct Display: Sendable, Equatable {
        public var stage: Stage
        /// Metres of the tour still to ride; the whole tour while approaching.
        public var remaining: Double
        /// Whole metres still to climb; `nil` for a tour without heights.
        public var remainingAscent: Int?
        /// Metres of the whole tour.
        public var length: Double
        /// The way back while off the line; `nil` otherwise, and before the nearest place is known.
        public var back: Back?
    }

    /// The next hint follows “then” when it starts at most this far behind the shown one.
    public static let thenDistance = 100.0
    /// Metres a hint stays after its turn started, so it does not vanish right at the junction.
    public static let hintSlack = 10.0
    /// The destination counts as reached this close to the end of the line.
    public static let arrivalDistance = 40.0
    /// Metres of the tour to have followed before it can be reached, or half of a shorter tour: a
    /// loop passes its destination at the start.
    public static let arrivalFollowed = 200.0

    private var progress: RouteProgress
    private let instructions: TurnInstructions
    private let climb: Climb
    /// Where on the line the ride has been following it from; `nil` until it surely joined.
    private var followedFrom: Double?
    private var hasArrived = false

    public init(points: [PlannedTour.Point]) {
        progress = RouteProgress(points: points)
        instructions = TurnInstructions(points: points)
        climb = Climb(points: points)
    }

    /// Takes the next position of the ride.
    public mutating func update(latitude: Double, longitude: Double) {
        guard !hasArrived else { return }
        progress.update(latitude: latitude, longitude: longitude)
        guard progress.isSure, progress.state == .onRoute, let along = progress.distanceAlong else { return }
        // The place counts only after `confirmDistance` along it, so the ride followed that much already.
        let from = min(followedFrom ?? .infinity, max(0, along - RouteProgress.confirmDistance))
        followedFrom = from
        if progress.remaining <= Self.arrivalDistance,
           along - from >= min(Self.arrivalFollowed, progress.length / 2) {
            hasArrived = true
        }
    }

    /// Metres along the tour where it was left, while the ride is off it: what the way back starts
    /// from (B-415, `WayBack`).
    public var leftAt: Double? {
        !hasArrived && progress.state == .offRoute ? progress.distanceAlong : nil
    }

    /// The last position that was fed in.
    public var position: PlannedTour.Point? { progress.position }

    public var display: Display {
        if hasArrived {
            return Display(stage: .arrived, remaining: 0, remainingAscent: climb.remaining(from: progress.length),
                           length: progress.length, back: nil)
        }
        let stage: Stage = switch progress.state {
        case .approaching: .approaching(metresToRoute: progress.distanceFromRoute)
        case .offRoute: .offRoute(metresToRoute: progress.distanceFromRoute)
        case .onRoute: .onRoute(next(from: progress.distanceAlong ?? 0))
        }
        return Display(stage: stage, remaining: progress.remaining,
                       remainingAscent: climb.remaining(from: progress.distanceAlong ?? 0), length: progress.length,
                       back: stage.isOff ? back : nil)
    }

    private var back: Back? {
        guard let position = progress.position, let along = progress.nearestAlong,
              let target = progress.point(at: along) else { return nil }
        let metres = GPXGeo.distance(position.latitude, position.longitude, target.latitude, target.longitude)
        let bearing = GPXGeo.bearing(position.latitude, position.longitude, target.latitude, target.longitude)
        return Back(bearing: (bearing + 360).truncatingRemainder(dividingBy: 360),
                    metres: Self.shownMetres(metres), target: target)
    }

    private func next(from along: Double) -> Next? {
        let turns = instructions.upcoming(from: along - Self.hintSlack)
        guard let turn = turns.first else { return nil }
        let behind = turns.dropFirst().first
        let then = behind.flatMap { $0.distance - turn.end <= Self.thenDistance ? Hint($0) : nil }
        return Next(metres: max(0, turn.distance - along), hint: Hint(turn), then: then)
    }

    /// A distance as the screen shows it, in whole metres: in steps of 5 below 100 m, of 10 below
    /// 500 m and of 50 above, so the figure does not flicker with every position.
    public static func shownMetres(_ metres: Double) -> Int {
        let step: Double = switch metres {
        case ..<100: 5
        case ..<500: 10
        default: 50
        }
        return Int((max(0, metres) / step).rounded() * step)
    }

    // MARK: - Climbing

    /// The metres climbed up to each point, counted like the ascent of the whole tour
    /// (`PlannedTour.climb`), so what is left starts at the tour's own figure.
    private struct Climb: Sendable, Equatable {
        /// Metres along the line of the points with a height, and the climb up to them.
        private var distances: [Double] = []
        private var climbed: [Double] = []

        init(points: [PlannedTour.Point]) {
            let along = PlannedTour.distances(of: points)
            var heights: [Double] = []
            for (index, point) in points.enumerated() {
                guard let altitude = point.altitude else { continue }
                distances.append(along[index])
                heights.append(altitude)
            }
            guard heights.count >= 2 else {
                distances = []
                return
            }
            let parameters = GPXSummaryParameters.standard
            climbed = GPXTrack.ascents(GPXTrack.median(heights, points: parameters.altitudeMedianPoints),
                                       threshold: parameters.ascentThreshold)
        }

        /// Whole metres from a distance along the line to its end; `nil` without heights.
        func remaining(from along: Double) -> Int? {
            guard let total = climbed.last else { return nil }
            var low = 0, high = distances.count
            while low < high {
                let mid = (low + high) / 2
                if distances[mid] <= along { low = mid + 1 } else { high = mid }
            }
            let done: Double
            if low == 0 {
                done = 0
            } else if low == distances.count {
                done = total
            } else {
                // Between two points the climb grows evenly with the distance.
                let span = distances[low] - distances[low - 1]
                let share = span > 0 ? (along - distances[low - 1]) / span : 0
                done = climbed[low - 1] + (climbed[low] - climbed[low - 1]) * share
            }
            return Int((total - done).rounded())
        }
    }
}
