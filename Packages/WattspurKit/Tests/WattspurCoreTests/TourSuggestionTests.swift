import Foundation
import Testing
@testable import WattspurCore

/// The tour that fits a ride (B-411). All lines are made up.
@Suite("TourSuggestion")
struct TourSuggestionTests {
    typealias Spot = MadeUpRoute.Spot

    private static func ride(_ corners: [Spot]) -> OverviewRoute {
        OverviewRoute(segments: [MadeUpRoute.along(corners).map { RoutePoint(latitude: $0.point.latitude, longitude: $0.point.longitude) }])
    }

    private static func candidate(_ corners: [Spot]) -> (id: UUID, candidate: TourSuggestion.Candidate) {
        let id = UUID()
        return (id, TourSuggestion.Candidate(id: id, points: MadeUpRoute.points(MadeUpRoute.along(corners))))
    }

    /// 4 km straight north.
    static let north = [Spot(0, 0), Spot(0, 4000)]
    /// 4 km straight east, 5 km away from it.
    static let elsewhere = [Spot(5000, 0), Spot(9000, 0)]

    @Test("A ride along a tour finds it, also between other tours")
    func finds() throws {
        let wanted = Self.candidate(Self.north)
        let other = Self.candidate(Self.elsewhere)
        let found = try #require(TourSuggestion.best(for: Self.ride(Self.north), among: [other.candidate, wanted.candidate]))
        #expect(found.tourID == wanted.id)
        #expect(found.onTourShare > 0.95 && found.covered > 0.95)
    }

    @Test("A ride with a small detour still fits")
    func detour() throws {
        let wanted = Self.candidate(Self.north)
        let ride = Self.ride([Spot(0, 0), Spot(0, 1800), Spot(150, 1900), Spot(150, 2200), Spot(0, 2300), Spot(0, 4000)])
        let found = try #require(TourSuggestion.best(for: ride, among: [wanted.candidate]))
        #expect(found.tourID == wanted.id)
        #expect(found.onTourShare >= TourSuggestion.minimumOnTour)
    }

    @Test("A ride somewhere else finds none")
    func none() {
        let tour = Self.candidate(Self.north)
        #expect(TourSuggestion.best(for: Self.ride(Self.elsewhere), among: [tour.candidate]) == nil)
        #expect(TourSuggestion.best(for: Self.ride(Self.north), among: []) == nil)
    }

    @Test("A short piece of a long tour is no match, the tour is not covered")
    func partOfTour() {
        let long = Self.candidate([Spot(0, 0), Spot(0, 12_000)])
        #expect(TourSuggestion.best(for: Self.ride([Spot(0, 0), Spot(0, 3000)]), among: [long.candidate]) == nil)
    }

    @Test("A ride that mostly leaves the tour is no match")
    func leaves() {
        let tour = Self.candidate(Self.north)
        let ride = Self.ride([Spot(0, 0), Spot(0, 500), Spot(2000, 800), Spot(2000, 4000)])
        #expect(TourSuggestion.best(for: ride, among: [tour.candidate]) == nil)
    }

    @Test("Of two fitting tours the better fit wins")
    func better() throws {
        let exact = Self.candidate(Self.north)
        // The same way, but the tour goes 2 km further on: less of it is covered.
        let longer = Self.candidate([Spot(0, 0), Spot(0, 6000)])
        let found = try #require(TourSuggestion.best(for: Self.ride(Self.north), among: [longer.candidate, exact.candidate]))
        #expect(found.tourID == exact.id)
    }
}
