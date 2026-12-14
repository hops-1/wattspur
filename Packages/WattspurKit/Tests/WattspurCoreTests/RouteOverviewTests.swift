import Foundation
import Testing
@testable import WattspurCore

@Suite("Saved routes and new rides on them")
struct RouteOverviewTests {
    private let route = UUID(), other = UUID()
    private let first = UUID(), second = UUID(), third = UUID()

    @Test("A new ride on a known route is told once, several add up until dismissed")
    func newcomers() {
        var joins = RouteJoins()
        let keys = [route: "a"]
        // The first computation only learns the routes.
        joins.take([first: route], previous: [:], fresh: [first], routes: keys)
        #expect(joins.current == nil)
        joins.take([first: route, second: route], previous: [first: route], fresh: [first, second], routes: keys)
        #expect(joins.current?.routeID == route)
        #expect(joins.current?.rideIDs == [second])
        joins.take([first: route, second: route, third: route], previous: [first: route, second: route],
                   fresh: [first, second, third], routes: keys)
        #expect(joins.current?.rideIDs == [third, second])
        joins.dismiss()
        // Told already: not again, even after the membership was lost in between.
        joins.take([second: route], previous: [:], fresh: [second], routes: keys)
        #expect(joins.current == nil)
    }

    @Test("A route that was just saved or changed, and old rides, announce nothing")
    func quiet() {
        var joins = RouteJoins()
        joins.take([:], previous: [:], fresh: [first], routes: [route: "a"])
        joins.take([first: other], previous: [:], fresh: [first], routes: [route: "a", other: "b"])
        #expect(joins.current == nil)
        joins.take([first: other, second: route], previous: [first: other], fresh: [first], routes: [route: "a", other: "b"])
        #expect(joins.current == nil)
        joins.take([third: route], previous: [:], fresh: [third], routes: [route: "changed"])
        #expect(joins.current == nil)
    }

    @Test("Of several routes the one with most new rides is told")
    func most() {
        var joins = RouteJoins()
        let keys = [route: "a", other: "b"]
        joins.take([:], previous: [:], fresh: [], routes: keys)
        joins.take([first: route, second: other, third: other], previous: [:], fresh: [first, second, third], routes: keys)
        #expect(joins.current?.routeID == other)
        #expect(Set(joins.current?.rideIDs ?? []) == [second, third])
    }

    @Test("Rides of a saved route are left out of the suggestions; counting knows unknown rides")
    func overview() {
        let points = (0...100).map { RoutePoint(latitude: 50 + Double($0) * 0.0002, longitude: 9) }
        let line = OverviewRoute(segments: [points])
        var index = RouteIndex()
        let rides = (0..<4).map { _ in UUID() }
        for id in rides { index.insert(id, route: line) }

        let free = RouteGrouping.overview(of: [], in: index, rides: rides, threshold: 0.9)
        #expect(free.suggestions.first?.count == 4)
        #expect(free.routeOfRide.isEmpty)

        let spec = RouteGrouping.Spec(id: route, route: line, threshold: 0.9, includeReverse: false)
        let saved = RouteGrouping.overview(of: [spec], in: index, rides: rides, threshold: 0.9)
        #expect(saved.suggestions.isEmpty)
        #expect(saved.count(in: route) == 4)
        #expect(index.count(similarTo: rides[0], threshold: 0.9) == 3)
        #expect(index.count(similarTo: UUID(), threshold: 0.9) == nil)
    }
}
