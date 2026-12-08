import Foundation
import Testing
@testable import WattspurCore

/// Tours and rides for the tests: made up, in flat metres around one invented place, never real
/// rides (NFR-01, NFR-12). The line is laid out as x east, y north, points every 25 m.
private enum Lines {
    static let cosine = cos(50 * Double.pi / 180)

    /// A line through the corners (metres), with a point every `spacing` metres.
    static func through(_ corners: [(Double, Double)], spacing: Double = 25) -> [(x: Double, y: Double)] {
        var out: [(x: Double, y: Double)] = []
        for (a, b) in zip(corners, corners.dropFirst()) {
            let length = hypot(b.0 - a.0, b.1 - a.1)
            let steps = max(1, Int((length / spacing).rounded()))
            for i in 0..<steps {
                let f = Double(i) / Double(steps)
                out.append((a.0 + (b.0 - a.0) * f, a.1 + (b.1 - a.1) * f))
            }
        }
        if let last = corners.last { out.append((last.0, last.1)) }
        return out
    }

    static func route(_ line: [(x: Double, y: Double)], noise: Double = 0, seed: UInt64 = 3) -> [RoutePoint] {
        var state = seed
        func jitter() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return (Double(state >> 33) / Double(1 << 31) - 0.5) * 2 * noise
        }
        return line.map { p in
            RoutePoint(latitude: 50 + (p.y + jitter()) / 110_540,
                       longitude: 9 + (p.x + jitter()) / (111_320 * cosine))
        }
    }

    static func tour(_ corners: [(Double, Double)]) -> [PlannedTour.Point] {
        route(through(corners)).map { PlannedTour.Point(latitude: $0.latitude, longitude: $0.longitude) }
    }

    static func ride(_ corners: [(Double, Double)], noise: Double = 0) -> OverviewRoute {
        OverviewRoute(segments: [route(through(corners), noise: noise)])
    }
}

@Suite("TourComparison")
struct TourComparisonTests {
    /// 4 km straight east.
    static let straight: [(Double, Double)] = [(0, 0), (4000, 0)]
    /// The same 4 km with a 600 m bump to the north between 1500 m and 2500 m (about 1.8 km long).
    static let bumpy: [(Double, Double)] = [(0, 0), (1500, 0), (1750, 600), (2250, 600), (2500, 0), (4000, 0)]

    @Test("a ride on the line follows the tour")
    func followed() throws {
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: Lines.ride(Self.straight)))
        #expect(result.followedTour)
        #expect(result.onTourShare > 0.99)
        #expect(abs(result.plannedLength - 4000) < 20)
        #expect(abs(result.riddenLength - 4000) < 20)
    }

    @Test("GPS noise of a few metres and a 20 m offset still follow")
    func noiseAndOffset() throws {
        let shifted = Lines.ride([(0, 18), (4000, 18)], noise: 6)
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: shifted))
        #expect(result.followedTour)
        #expect(result.onTourShare > 0.95)
    }

    @Test("a detour is found, with its length and the stretch it replaces")
    func detour() throws {
        // The tour is straight; the ride goes round a block of 600 m to the north between 1500 and 2500 m.
        let ride = Lines.ride(Self.bumpy)
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        let deviation = try #require(result.deviations.first)
        #expect(result.deviations.count == 1)
        #expect(deviation.kind == .detour)
        #expect(abs((deviation.plannedLength ?? 0) - 1000) < 60)
        #expect(deviation.riddenLength > 1200)
        #expect((deviation.difference ?? 0) > 200)
        #expect(abs(deviation.startMetres - 1500) < 80)
        #expect(!deviation.points.isEmpty)
        #expect(result.onTourShare > 0.6 && result.onTourShare < 0.9)
    }

    @Test("a shortcut is found, and the tour stretch it skipped")
    func shortcut() throws {
        // The tour has the bump, the ride goes straight.
        let result = try #require(TourComparison(tour: Lines.tour(Self.bumpy), ride: Lines.ride(Self.straight)))
        #expect(result.notRidden.count == 1)
        let skipped = try #require(result.notRidden.first)
        #expect(!skipped.reachesEnd)
        #expect(skipped.length > 1600 && skipped.length < 1850)
        // The ride itself stays on the straight tour part only where the tour is: the straight
        // part of the ride between 1500 and 2500 m is off the tour and replaces the whole bump.
        let deviation = try #require(result.deviations.first)
        #expect(deviation.kind == .shortcut)
        #expect((deviation.difference ?? 0) < -200)
    }

    @Test("a ride that stops early leaves the end of the tour not ridden")
    func abandoned() throws {
        let ride = Lines.ride([(0, 0), (2500, 0)])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.deviations.isEmpty)
        let missed = try #require(result.notRidden.first)
        #expect(result.notRidden.count == 1)
        #expect(missed.reachesEnd)
        #expect(abs(missed.fromMetres - 2500) < 60)
        #expect(abs(result.notRiddenLength - 1500) < 80)
        #expect(result.onTourShare > 0.99)
    }

    @Test("a gap in the track is a stretch not ridden, not a deviation")
    func trackGap() throws {
        let first = Lines.route(Lines.through([(0, 0), (1500, 0)]))
        let second = Lines.route(Lines.through([(2500, 0), (4000, 0)]))
        let ride = OverviewRoute(segments: [first, second])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.deviations.isEmpty)
        let missed = try #require(result.notRidden.first)
        #expect(result.notRidden.count == 1)
        #expect(!missed.reachesEnd)
        #expect(abs(missed.length - 1000) < 120)
        // The gap does not count as ridden distance.
        #expect(abs(result.riddenLength - 3000) < 60)
    }

    @Test("riding to the start of the tour is an open deviation, not a detour")
    func approach() throws {
        // 500 m on a side road to the north, then the tour.
        let ride = Lines.ride([(0, 600), (0, 100), (0, 0), (4000, 0)])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        let first = try #require(result.deviations.first)
        #expect(result.deviations.count == 1)
        #expect(first.kind == .open)
        #expect(first.plannedLength == nil && first.difference == nil)
        #expect(first.startMetres < 20)
    }

    @Test("a stretch shorter than the minimum is no deviation")
    func shortSideStep() throws {
        // 50 m to the side for about 20 m: a parking bay, a crossing.
        let ride = Lines.ride([(0, 0), (1000, 0), (1005, 50), (1025, 50), (1030, 0), (4000, 0)])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.deviations.isEmpty)
        #expect(result.notRidden.isEmpty)
    }

    @Test("a loop ridden the other way round still follows the tour")
    func reversed() throws {
        let loop: [(Double, Double)] = [(0, 0), (1500, 0), (1500, 1500), (0, 1500), (0, 0)]
        let result = try #require(TourComparison(tour: Lines.tour(loop), ride: Lines.ride(loop.reversed())))
        #expect(result.followedTour)
        #expect(result.onTourShare > 0.95)
    }

    @Test("on a loop, leaving the tour at its end and rejoining at its start is no shortcut of the whole tour")
    func loopWrap() throws {
        let loop: [(Double, Double)] = [(0, 0), (1500, 0), (1500, 1500), (0, 1500), (0, 0)]
        // Round the loop, a detour of 200 m at the finish, back on the line at the start.
        let ride = Lines.ride([(0, 0), (1500, 0), (1500, 1500), (0, 1500), (0, 20), (-100, -60), (-100, -100), (60, -100), (100, 0), (600, 0)])
        let result = try #require(TourComparison(tour: Lines.tour(loop), ride: ride))
        let deviation = try #require(result.deviations.first { $0.startMetres > 5000 })
        #expect((deviation.plannedLength ?? 0) < 1000)
    }

    @Test("a ride far from the tour is all deviation and the whole tour is not ridden")
    func elsewhere() throws {
        let ride = Lines.ride([(0, 2000), (4000, 2000)])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.onTourShare < 0.01)
        #expect(result.notRiddenLength > 3800)
    }

    @Test("a ride in several parts: a stretch off the tour at the end of one part and the start of the next stays two deviations")
    func severalPartsOffTour() throws {
        // Part one rides the tour, then leaves it to the north and stops there; part two starts
        // at that place, stays off the tour for 300 m, then rejoins it.
        let first = Lines.route(Lines.through([(0, 0), (1500, 0), (1500, 300)]))
        let second = Lines.route(Lines.through([(1500, 300), (1800, 300), (1800, 0), (4000, 0)]))
        let ride = OverviewRoute(segments: [first, second])
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.deviations.count == 2)
        let one = try #require(result.deviations.first)
        let two = try #require(result.deviations.last)
        #expect(one.kind == .open)
        #expect(two.startMetres > one.startMetres)
        // The ridden distance leaves out the gap between the parts (none here: they meet).
        #expect(abs(result.riddenLength - (1800 + 300 + 300 + 2200)) < 120)
    }

    @Test("a ride in three parts with gaps on the tour counts only the ridden metres")
    func severalPartsOnTour() throws {
        let parts = [[(0.0, 0.0), (1000, 0)], [(1500, 0), (2500, 0)], [(3000, 0), (4000, 0)]]
        let ride = OverviewRoute(segments: parts.map { Lines.route(Lines.through($0)) })
        let result = try #require(TourComparison(tour: Lines.tour(Self.straight), ride: ride))
        #expect(result.deviations.isEmpty)
        #expect(result.notRidden.count == 2)
        #expect(abs(result.riddenLength - 3000) < 60)
        #expect(abs(result.notRiddenLength - 1000) < 200)
    }

    @Test("without a line there is nothing to compare")
    func empty() {
        #expect(TourComparison(tour: [], ride: Lines.ride(Self.straight)) == nil)
        #expect(TourComparison(tour: Lines.tour(Self.straight), ride: OverviewRoute(segments: [])) == nil)
        let dot = OverviewRoute(segments: [[RoutePoint(latitude: 50, longitude: 9)]])
        #expect(TourComparison(tour: Lines.tour(Self.straight), ride: dot) == nil)
    }
}
