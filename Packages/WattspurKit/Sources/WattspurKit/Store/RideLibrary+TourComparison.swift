import Foundation
import SwiftData
import WattspurCore

/// What a page “planned vs. ridden” needs of one ride and the tour it followed (B-409), copied out
/// of the store so the comparison can be worked out off the main thread.
public struct TourComparisonInput: Sendable, Equatable, Identifiable {
    public var id: UUID { rideID }
    public var rideID: UUID
    public var rideName: String
    public var rideDate: Date
    /// Metres, as the ride's summary says.
    public var rideDistance: Double
    public var rideAscent: Int?
    public var ride: OverviewRoute
    public var tourID: UUID
    public var tourName: String
    public var tourDistance: Double
    public var tourAscent: Int?
    public var tourPoints: [PlannedTour.Point]

    /// `nil` if the ride or the tour has no usable line.
    public func compare() -> TourComparison? {
        TourComparison(tour: tourPoints, ride: ride)
    }
}

/// One ride that followed a tour, for the list on the tour's page.
public struct RideOfTour: Sendable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var date: Date
    public var distance: Double
}

extension RideLibrary {
    /// The ride and the tour it followed; `nil` for a ride without a tour, one whose tour is gone or
    /// in the trash, or one without GPS.
    public func tourComparisonInput(rideID: UUID) -> TourComparisonInput? {
        guard let ride = ride(withID: rideID), !ride.isInTrash, let tourID = ride.plannedRouteID,
              let tour = plannedRoute(withID: tourID), !tour.isInTrash,
              let route = ride.overviewRoute, !route.isEmpty else { return nil }
        return TourComparisonInput(rideID: ride.id, rideName: ride.name, rideDate: ride.startDate,
                                   rideDistance: ride.distance, rideAscent: ride.totalAscent, ride: route,
                                   tourID: tour.id, tourName: tour.name, tourDistance: tour.distance,
                                   tourAscent: tour.ascent, tourPoints: tour.points)
    }

    /// The rides outside the trash that followed a tour, newest first.
    public func rides(following tourID: UUID) -> [RideOfTour] {
        let descriptor = FetchDescriptor<Ride>(
            predicate: #Predicate<Ride> { $0.deletedAt == nil && $0.mergedInto == nil && $0.plannedRouteID == tourID },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)])
        let rides = LibraryFetch.fetchOrEmpty(descriptor, in: context)
        return rides.filter { !$0.isSample }.map { RideOfTour(id: $0.id, name: $0.name, date: $0.startDate, distance: $0.distance) }
    }
}
