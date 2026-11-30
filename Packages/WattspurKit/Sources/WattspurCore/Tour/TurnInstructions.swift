import Foundation

/// The turn hints of a planned tour (B-375), from the shape of the line only: no map data and no
/// street names.
///
/// The rule chosen in V-26 (docs/BACKLOG.md, “Ergebnis V-26”):
/// 1. For the hints only, points closer than `minimumStep` to the one before are dropped, and so are
///    out-and-back stubs: the line leaves a point and comes back to it within `spurLength`.
/// 2. A turn is a change of direction of more than `threshold` within `window` metres of the line.
///    Points at its edges that turn `edgeAngle` or less do not belong to it.
/// 3. Turns the same way up to `mergeGap` apart are one, opposite ones only up to `jogGap`. What
///    then stays at `threshold` or less gives no hint.
/// 4. No hint for a turn that starts in the first or ends in the last `endDistance` metres.
/// 5. The kind comes from the sum of the angles; the hint is where the turn starts.
public struct TurnInstructions: Sendable, Equatable {
    public struct Turn: Sendable, Equatable {
        public enum Kind: Sendable, Equatable, CaseIterable {
            case slight, normal, sharp, uTurn

            /// The kind for a change of direction in degrees, either way: slight below 60, normal
            /// below 120, sharp below 155, else a U-turn.
            public init(angle: Double) {
                switch abs(angle) {
                case ..<60: self = .slight
                case ..<120: self = .normal
                case ..<155: self = .sharp
                default: self = .uTurn
                }
            }
        }

        public enum Direction: Sendable, Equatable {
            case left, right
        }

        /// Metres along the whole line to where the turn starts, as in `RouteProgress`.
        public var distance: Double
        /// Metres along the whole line to where it ends.
        public var end: Double
        /// Degrees of the change of direction, positive to the right.
        public var angle: Double

        public init(distance: Double, end: Double, angle: Double) {
            self.distance = distance
            self.end = end
            self.angle = angle
        }

        public var kind: Kind { Kind(angle: angle) }
        public var direction: Direction { angle < 0 ? .left : .right }
    }

    static let minimumStep = 0.5
    /// How close the line has to come back to a point to make a stub, in metres.
    static let spurWidth = 3.0
    /// The longest stub, there and back, in metres.
    static let spurLength = 120.0
    static let threshold = 45.0
    static let window = 25.0
    static let edgeAngle = 3.0
    static let mergeGap = 30.0
    static let jogGap = 15.0
    static let endDistance = 30.0

    /// The turns in the order of the line.
    public let turns: [Turn]

    public init(points: [PlannedTour.Point]) {
        turns = Self.turns(of: Shape(points: points))
    }

    /// The turns that start at or behind a distance along the line, the next one first.
    public func upcoming(from metres: Double) -> ArraySlice<Turn> {
        var low = 0, high = turns.count
        while low < high {
            let mid = (low + high) / 2
            if turns[mid].distance < metres { low = mid + 1 } else { high = mid }
        }
        return turns[low...]
    }

    // MARK: - The line the hints come from

    private struct Shape {
        /// Metres along the cleaned line to each of its points.
        var along: [Double] = []
        /// Metres along the whole line to the same points.
        var original: [Double] = []
        /// The change of direction at each point in degrees, positive to the right; 0 at both ends.
        var angle: [Double] = []

        var count: Int { along.count }

        init(points: [PlannedTour.Point]) {
            let distances = PlannedTour.distances(of: points)
            var kept = Self.spaced(points, Array(points.indices))
            kept = Self.spaced(points, Self.withoutSpurs(points, kept))
            for (position, index) in kept.enumerated() {
                original.append(distances[index])
                if position == 0 {
                    along.append(0)
                } else {
                    along.append(along[position - 1] + Self.metres(points[kept[position - 1]], points[index]))
                }
            }
            angle = Array(repeating: 0, count: kept.count)
            guard kept.count > 2 else { return }
            for position in 1..<(kept.count - 1) {
                let point = points[kept[position]]
                let before = Self.bearing(points[kept[position - 1]], point)
                let after = Self.bearing(point, points[kept[position + 1]])
                var change = (after - before).truncatingRemainder(dividingBy: 360)
                if change > 180 { change -= 360 }
                if change <= -180 { change += 360 }
                angle[position] = change
            }
        }

        /// The indices without points closer than `minimumStep` to the one kept before: they carry
        /// no direction.
        private static func spaced(_ points: [PlannedTour.Point], _ indices: [Int]) -> [Int] {
            var result: [Int] = []
            result.reserveCapacity(indices.count)
            for index in indices {
                if let last = result.last, metres(points[last], points[index]) < minimumStep { continue }
                result.append(index)
            }
            return result
        }

        /// The indices without out-and-back stubs.
        private static func withoutSpurs(_ points: [PlannedTour.Point], _ indices: [Int]) -> [Int] {
            var result: [Int] = []
            result.reserveCapacity(indices.count)
            var i = 0
            while i < indices.count {
                let start = points[indices[i]]
                // The latest point at which the line, having left this one, is back at it.
                var back: Int?
                var length = 0.0
                var left = false
                var j = i + 1
                while j < indices.count {
                    length += metres(points[indices[j - 1]], points[indices[j]])
                    if length > spurLength { break }
                    if metres(start, points[indices[j]]) > spurWidth {
                        left = true
                    } else if left {
                        back = j
                    }
                    j += 1
                }
                result.append(indices[i])
                i = (back ?? i) + 1
            }
            return result
        }

        private static func metres(_ a: PlannedTour.Point, _ b: PlannedTour.Point) -> Double {
            GPXGeo.distance(a.latitude, a.longitude, b.latitude, b.longitude)
        }

        private static func bearing(_ a: PlannedTour.Point, _ b: PlannedTour.Point) -> Double {
            GPXGeo.bearing(a.latitude, a.longitude, b.latitude, b.longitude)
        }

        func sum(_ range: ClosedRange<Int>) -> Double { angle[range].reduce(0, +) }
    }

    // MARK: - The rule

    private static func turns(of shape: Shape) -> [Turn] {
        guard shape.count > 2 else { return [] }
        let found = (spans(of: shape, side: 1) + spans(of: shape, side: -1)).sorted { $0.lowerBound < $1.lowerBound }

        var merged: [(range: ClosedRange<Int>, angle: Double)] = []
        for range in found {
            let angle = shape.sum(range)
            if let last = merged.last {
                let gap = shape.along[range.lowerBound] - shape.along[last.range.upperBound]
                if gap <= (last.angle * angle > 0 ? mergeGap : jogGap) {
                    let joined = last.range.lowerBound...max(last.range.upperBound, range.upperBound)
                    merged[merged.count - 1] = (joined, shape.sum(joined))
                    continue
                }
            }
            merged.append((range, angle))
        }

        let length = shape.along[shape.count - 1]
        return merged.compactMap { turn in
            guard abs(turn.angle) > threshold,
                  shape.along[turn.range.lowerBound] >= endDistance,
                  shape.along[turn.range.upperBound] <= length - endDistance else { return nil }
            return Turn(distance: shape.original[turn.range.lowerBound],
                        end: shape.original[turn.range.upperBound], angle: turn.angle)
        }
    }

    /// The stretches that turn to one side (1 right, -1 left) by more than `threshold` within
    /// `window` metres; overlapping ones are joined.
    private static func spans(of shape: Shape, side: Double) -> [ClosedRange<Int>] {
        var found: [ClosedRange<Int>] = []
        for i in 1..<(shape.count - 1) {
            var sum = 0.0
            var j = i
            while j < shape.count - 1, shape.along[j] - shape.along[i] <= window {
                sum += shape.angle[j]
                if sum * side > threshold {
                    var first = i, last = j
                    while first < last, shape.angle[first] * side <= edgeAngle { first += 1 }
                    while last > first, shape.angle[last] * side <= edgeAngle { last -= 1 }
                    found.append(first...last)
                }
                j += 1
            }
        }
        var joined: [ClosedRange<Int>] = []
        for span in found.sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if let last = joined.last, span.lowerBound <= last.upperBound {
                joined[joined.count - 1] = last.lowerBound...max(last.upperBound, span.upperBound)
            } else {
                joined.append(span)
            }
        }
        return joined
    }
}
