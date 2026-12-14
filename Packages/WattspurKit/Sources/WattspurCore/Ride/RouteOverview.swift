import Foundation

extension RouteGrouping {
    /// The saved routes' rides and the rides that could become a route (B-121).
    public struct Overview: Sendable, Equatable {
        /// Rides on the same route that belong to no saved route yet, largest first.
        public var suggestions: [Suggestion]
        /// Ride → the saved route it belongs to.
        public var routeOfRide: [UUID: UUID]

        public init(suggestions: [Suggestion], routeOfRide: [UUID: UUID]) {
            self.suggestions = suggestions
            self.routeOfRide = routeOfRide
        }

        public func count(in routeID: UUID) -> Int { routeOfRide.values.filter { $0 == routeID }.count }
    }

    /// Which rides belong to the saved routes, and new routes among the `rides` left over.
    public static func overview(of specs: [Spec], in index: RouteIndex, rides: [UUID],
                                threshold: Double) -> Overview {
        let routeOfRide = memberships(of: specs, in: index)
        let open = rides.filter { routeOfRide[$0] == nil }
        return Overview(suggestions: suggest(in: index, candidates: open, threshold: threshold), routeOfRide: routeOfRide)
    }
}

extension RouteIndex {
    /// How many other rides are on the route of a ride; `nil` for a ride the index does not have.
    public func count(similarTo id: UUID, threshold: Double) -> Int? {
        contains(id) ? similar(to: id, threshold: threshold).count : nil
    }
}

/// Tells once when new rides landed on a saved route, e.g. after an import.
public struct RouteJoins: Sendable, Equatable {
    public struct Join: Sendable, Equatable, Identifiable {
        public let id = UUID()
        public var routeID: UUID
        public var rideIDs: [UUID]
    }

    /// What to tell now; `nil` once dismissed.
    public private(set) var current: Join?
    private var notified = Set<UUID>()
    /// The saved routes of the last computation, so a route that was just saved or changed does not
    /// announce the rides it now takes in.
    private var knownRoutes = Set<String>()

    public init() {}

    /// Takes a new computation. `previous` is the membership before it, `fresh` the rides that
    /// count as new, `routes` a text per saved route that changes when its settings change.
    public mutating func take(_ routeOfRide: [UUID: UUID], previous: [UUID: UUID], fresh: Set<UUID>,
                              routes: [UUID: String]) {
        let newcomers = routeOfRide.filter { ride, route in
            fresh.contains(ride) && previous[ride] == nil && !notified.contains(ride)
                && routes[route].map(knownRoutes.contains) == true
        }
        knownRoutes = Set(routes.values)
        guard !newcomers.isEmpty else { return }
        notified.formUnion(newcomers.keys)
        // Several routes at once: the one with most new rides.
        let byRoute = Dictionary(grouping: newcomers, by: \.value)
        guard let top = byRoute.max(by: { $0.value.count < $1.value.count }) else { return }
        var ids = top.value.map(\.key)
        if let old = current, old.routeID == top.key { ids += old.rideIDs }
        current = Join(routeID: top.key, rideIDs: ids)
    }

    public mutating func dismiss() { current = nil }
}
