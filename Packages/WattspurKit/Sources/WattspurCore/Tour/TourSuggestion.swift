import Foundation

/// Which planned tour a ride followed, for a ride that is not linked with one (B-411): the tour with
/// the best fit, if the ride stayed on it for most of its way and covered most of the tour. The fit
/// is `TourComparison`'s: a ridden point is on the tour within its tolerance.
///
/// A short ride on a part of a long tour is no match (the tour is not covered), and neither is a
/// long ride that only crosses a tour. Where two tours fit, the one with the better fit wins.
public struct TourSuggestion: Sendable, Equatable {
    /// A tour to try, with the line the comparison needs.
    public struct Candidate: Sendable, Equatable {
        public var id: UUID
        public var points: [PlannedTour.Point]

        public init(id: UUID, points: [PlannedTour.Point]) {
            self.id = id
            self.points = points
        }
    }

    /// At least this share of the ride must be on the tour, 0…1.
    public static let minimumOnTour = 0.8
    /// At least this share of the tour must be ridden, 0…1.
    public static let minimumCovered = 0.5

    public var tourID: UUID
    /// Share of the ride on the tour, 0…1.
    public var onTourShare: Double
    /// Share of the tour that the ride covered, 0…1.
    public var covered: Double

    /// The best fitting tour, or `nil` when none fits well enough.
    public static func best(for ride: OverviewRoute, among candidates: [Candidate]) -> TourSuggestion? {
        guard let box = Box(ride) else { return nil }
        var best: (TourSuggestion, score: Double)?
        for candidate in candidates {
            // A tour far from the ride cannot fit; skip the finer work.
            guard let tourBox = Box(candidate.points), box.overlaps(tourBox),
                  let comparison = TourComparison(tour: candidate.points, ride: ride) else { continue }
            let covered = max(0, 1 - comparison.notRiddenLength / comparison.plannedLength)
            guard comparison.onTourShare >= minimumOnTour, covered >= minimumCovered else { continue }
            let score = comparison.onTourShare * covered
            if score > best?.score ?? 0 {
                best = (TourSuggestion(tourID: candidate.id, onTourShare: comparison.onTourShare, covered: covered), score)
            }
        }
        return best?.0
    }

    /// A bounding box in degrees, a little wider than the comparison's tolerance.
    private struct Box {
        var minLatitude: Double, maxLatitude: Double, minLongitude: Double, maxLongitude: Double
        static let margin = 0.001 // about 100 m

        init?(_ ride: OverviewRoute) {
            self.init(ride.segments.joined().map { ($0.latitude, $0.longitude) })
        }

        init?(_ points: [PlannedTour.Point]) {
            self.init(points.map { ($0.latitude, $0.longitude) })
        }

        private init?(_ pairs: [(Double, Double)]) {
            guard let first = pairs.first else { return nil }
            minLatitude = first.0; maxLatitude = first.0; minLongitude = first.1; maxLongitude = first.1
            for (latitude, longitude) in pairs {
                minLatitude = min(minLatitude, latitude); maxLatitude = max(maxLatitude, latitude)
                minLongitude = min(minLongitude, longitude); maxLongitude = max(maxLongitude, longitude)
            }
        }

        func overlaps(_ other: Box) -> Bool {
            minLatitude - Self.margin <= other.maxLatitude && other.minLatitude - Self.margin <= maxLatitude
                && minLongitude - Self.margin <= other.maxLongitude && other.minLongitude - Self.margin <= maxLongitude
        }
    }
}
