import Foundation

/// The ride list shows only rides on the route of one ride or of a saved route (B-118, B-119,
/// ROUTE-02…05). The app keeps one in its content view, so it survives opening a ride and
/// switching sections.
public struct SimilarRidesFilter: Equatable, Sendable {
    public enum Sort: String, CaseIterable, Identifiable, Sendable {
        case similarity, date
        public var id: String { rawValue }
    }

    /// What the rides are compared with: one ride, or a saved route (B-121).
    public enum Subject: Hashable, Sendable {
        case ride(UUID)
        case route(UUID)
    }

    /// What a search asks for; two equal queries give the same answer.
    public struct Query: Hashable, Sendable {
        public var subject: Subject
        public var threshold: Double
        public var includeReverse: Bool

        public init(subject: Subject, threshold: Double, includeReverse: Bool) {
            self.subject = subject
            self.threshold = threshold
            self.includeReverse = includeReverse
        }
    }

    public var subject: Subject
    public var threshold: Double
    public var includeReverse = false
    public var sort: Sort = .similarity

    public init(referenceID: UUID, threshold: Double) {
        subject = .ride(referenceID)
        self.threshold = threshold
    }

    public init(routeID: UUID, threshold: Double, includeReverse: Bool) {
        subject = .route(routeID)
        self.threshold = threshold
        self.includeReverse = includeReverse
    }

    /// The ride asked about; `nil` for a saved route.
    public var referenceID: UUID? {
        if case .ride(let id) = subject { id } else { nil }
    }

    /// The saved route asked about; `nil` for a ride.
    public var routeID: UUID? {
        if case .route(let id) = subject { id } else { nil }
    }

    public var query: Query {
        .init(subject: subject, threshold: threshold, includeReverse: includeReverse)
    }

    /// Can the search start from this ride? Needs a route, and the ride has to count (not the sample
    /// ride, not the trash, not a part of a merged ride).
    public static func canStart(from ride: Ride) -> Bool {
        ride.countsForSimilarRoutes && ride.overviewRouteData != nil
    }
}
