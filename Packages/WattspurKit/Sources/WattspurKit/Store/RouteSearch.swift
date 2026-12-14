import Foundation
import WattspurCore

/// The search behind "rides on this route" (B-118, B-121): what is asked, what is found and when
/// the answer is out of date.
public enum RouteSearch {
    public struct Outcome: Sendable, Equatable {
        public var query: SimilarRidesFilter.Query
        /// `libraryKey` of the rides searched.
        public var key: Int
        public var hits: [RouteIndex.Hit]
        /// `false` if the ride or route has no usable shape (no GPS, a few metres).
        public var referenceHasRoute: Bool

        public init(query: SimilarRidesFilter.Query, key: Int, hits: [RouteIndex.Hit], referenceHasRoute: Bool) {
            self.query = query
            self.key = key
            self.hits = hits
            self.referenceHasRoute = referenceHasRoute
        }
    }

    /// `route` is the saved route's own copy, for a query about a saved route.
    public static func run(_ query: SimilarRidesFilter.Query, key: Int, route: OverviewRoute?,
                           in index: RouteIndex) -> Outcome {
        func outcome(_ hits: [RouteIndex.Hit], _ hasRoute: Bool) -> Outcome {
            Outcome(query: query, key: key, hits: hits, referenceHasRoute: hasRoute)
        }
        switch query.subject {
        case .ride(let id):
            return outcome(index.similar(to: id, threshold: query.threshold, includeReverse: query.includeReverse),
                           index.contains(id))
        case .route:
            guard let route, let signature = RouteSignature(route) else { return outcome([], false) }
            return outcome(index.similar(to: signature, threshold: query.threshold,
                                         includeReverse: query.includeReverse), true)
        }
    }

    /// Changes whenever a route, or whether a ride takes part, changes.
    @MainActor
    public static func libraryKey(_ rides: [Ride]) -> Int {
        var hasher = Hasher()
        for ride in rides {
            hasher.combine(ride.id)
            hasher.combine(ride.overviewRouteVersion)
            hasher.combine(ride.overviewRouteData?.count)
            hasher.combine(ride.deletedAt)
            hasher.combine(ride.isSample)
            hasher.combine(ride.mergedInto?.id)
        }
        return hasher.finalize()
    }
}

extension SimilarRidesFilter {
    /// The hits of the last search as the filter is now, which may be stricter than it was then;
    /// `nil` when the search was about something else.
    public func hits(from outcome: RouteSearch.Outcome?) -> [RouteIndex.Hit]? {
        guard let outcome, outcome.query.subject == subject else { return nil }
        return outcome.hits.filter {
            $0.score >= threshold && ($0.direction == .same || (includeReverse && $0.direction == .reverse))
        }
    }
}

extension RouteGroup {
    /// Changes when what decides the rides of the saved route is changed.
    public var settingsKey: String { "\(id)/\(threshold)/\(includeReverse)" }
}
