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

    /// The tour the ride most likely followed, for a ride without one (B-411); `nil` when the ride is
    /// linked already, has no GPS, or no tour fits. The comparison is worked out off the main thread:
    /// call `suggestion(for:)` of the input there.
    public func tourSuggestionInput(rideID: UUID) -> TourSuggestionInput? {
        guard let ride = ride(withID: rideID), !ride.isInTrash, ride.plannedRouteID == nil,
              let route = ride.overviewRoute, !route.isEmpty else { return nil }
        let tours = plannedRoutes().filter { !$0.points.isEmpty }
        guard !tours.isEmpty else { return nil }
        return TourSuggestionInput(
            rideID: rideID, ride: route,
            tours: tours.map { TourSuggestion.Candidate(id: $0.id, points: $0.points) },
            names: Dictionary(tours.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }))
    }

    /// The tours of the library outside the trash, for choosing one to compare a ride with (B-411).
    public func tourChoices() -> [TourChoice] {
        plannedRoutes().map { TourChoice(id: $0.id, name: $0.name, distance: $0.distance, ascent: $0.ascent, kind: $0.kind) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Links a ride with the tour it followed, or with none (`nil`), for the comparison (B-411).
    /// Returns whether anything changed.
    @discardableResult
    public func setTour(_ tourID: UUID?, forRide rideID: UUID) -> Bool {
        guard let ride = ride(withID: rideID), !ride.isInTrash, !ride.isSample else { return false }
        if let tourID, plannedRoute(withID: tourID) == nil { return false }
        return setPlannedRoute(ride, to: tourID)
    }
}

/// What the suggestion needs, copied out of the store so it can be worked out off the main thread (B-411).
public struct TourSuggestionInput: Sendable, Equatable {
    public var rideID: UUID
    public var ride: OverviewRoute
    public var tours: [TourSuggestion.Candidate]
    var names: [UUID: String]

    /// The best fitting tour with its name; `nil` when none fits.
    public func suggestion() -> (tourID: UUID, name: String, onTourShare: Double)? {
        guard let found = TourSuggestion.best(for: ride, among: tours) else { return nil }
        return (found.tourID, names[found.tourID] ?? "", found.onTourShare)
    }
}

/// One tour in the list for choosing (B-411).
public struct TourChoice: Sendable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var distance: Double
    public var ascent: Int?
    public var kind: BikeKind
}
