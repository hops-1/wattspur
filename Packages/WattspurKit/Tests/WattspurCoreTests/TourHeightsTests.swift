import Foundation
import Testing
@testable import WattspurCore

/// The grey part of the height profile while navigating (B-408). All lines are made up.
@Suite("Height profile of the route ahead")
struct TourHeightsTests {
    typealias Spot = MadeUpRoute.Spot

    /// 2 km straight north, climbing from 100 m to 200 m.
    private static let climbing: [PlannedTour.Point] = MadeUpRoute.along([Spot(0, 0), Spot(0, 2000)]).map { spot in
        var point = spot.point
        point.altitude = 100 + spot.north / 20
        return point
    }

    private static let length = PlannedTour.distances(of: climbing).last!

    private static func recorded(_ distance: Double, _ height: Double) -> [RecordingProfile.Point] {
        [RecordingProfile.Point(distance: distance, value: height)]
    }

    @Test("Before anything was recorded the whole tour, with its own heights")
    func wholeTour() throws {
        let heights = try #require(TourHeights(points: Self.climbing))
        let ahead = heights.ahead(remaining: Self.length, ridden: 0, after: [])
        #expect(ahead.count == RecordingProfile.defaultBins + 1)
        #expect(ahead.first!.distance == 0)
        #expect(abs(ahead.first!.value - 100) < 1)
        #expect(abs(ahead.last!.distance - Self.length) < 0.1)
        #expect(abs(ahead.last!.value - 200) < 1)
        #expect(zip(ahead, ahead.dropFirst()).allSatisfy { $0.distance < $1.distance })
    }

    @Test("The rest of the tour lies behind the ridden distance and meets the profile so far")
    func joins() throws {
        let heights = try #require(TourHeights(points: Self.climbing))
        // Half the tour left after 1.3 km ridden; the recording measures 30 m higher than the tour.
        let so = Self.recorded(1_295, 180)
        let ahead = heights.ahead(remaining: Self.length / 2, ridden: 1_300, after: so)
        #expect(ahead.first == so[0])
        #expect(ahead[1].distance == 1_300)
        #expect(abs(ahead[1].value - 180) < 0.001)
        #expect(abs(ahead.last!.distance - (1_300 + Self.length / 2)) < 0.1)
        // The climb still to ride is the tour's, 50 m.
        #expect(abs(ahead.last!.value - 230) < 1)
    }

    @Test("Nothing left at the destination")
    func arrived() throws {
        let heights = try #require(TourHeights(points: Self.climbing))
        #expect(heights.ahead(remaining: 0, ridden: 2_000, after: Self.recorded(1_995, 200)).isEmpty)
    }

    @Test("Without two heights there is no profile")
    func noHeights() {
        let flat = MadeUpRoute.points(MadeUpRoute.along([Spot(0, 0), Spot(0, 500)]))
        #expect(TourHeights(points: flat) == nil)
        var one = flat
        one[3].altitude = 120
        #expect(TourHeights(points: one) == nil)
    }

    @Test("Points far apart are filled in evenly, one outlier does not show")
    func sparse() throws {
        let line = (0...8).map { index in
            var point = Spot(0, Double(index) * 400).point
            point.altitude = index == 4 ? 600 : 100 + Double(index) * 10
            return point
        }
        let heights = try #require(TourHeights(points: line))
        let ahead = heights.ahead(remaining: PlannedTour.distances(of: line).last!, ridden: 0, after: [], bins: 32)
        #expect(ahead.count == 33)
        #expect(ahead.map(\.value).max()! < 200)
        // Halfway between the third and the fourth point.
        #expect(abs(ahead[10].value - 125) < 1)
    }

    @Test("Heights that end before the line do: the profile ends with them")
    func partialHeights() throws {
        var line = Self.climbing
        for index in line.indices where index > line.count / 2 { line[index].altitude = nil }
        let heights = try #require(TourHeights(points: line))
        let ahead = heights.ahead(remaining: Self.length, ridden: 0, after: [])
        #expect(abs(ahead.last!.distance - Self.length / 2) < 15)
        #expect(heights.ahead(remaining: Self.length / 4, ridden: 100, after: []).isEmpty)
    }

    @Test("Off the line the rest stays as it was where the line was left")
    func offRoute() throws {
        let line = Self.climbing
        let heights = try #require(TourHeights(points: line))
        var guidance = RouteGuidance(points: line)
        for spot in MadeUpRoute.along([Spot(0, 0), Spot(0, 500)]) {
            guidance.update(latitude: spot.point.latitude, longitude: spot.point.longitude)
        }
        let on = guidance.display
        for spot in MadeUpRoute.along([Spot(0, 500), Spot(300, 500)]) {
            guidance.update(latitude: spot.point.latitude, longitude: spot.point.longitude)
        }
        guard case .offRoute = guidance.display.stage else {
            Issue.record("expected to be off the route")
            return
        }
        let before = heights.ahead(remaining: on.remaining, ridden: 500, after: [])
        let after = heights.ahead(remaining: guidance.display.remaining, ridden: 800, after: [])
        #expect(abs((before.last!.distance - 500) - (after.last!.distance - 800)) < 45)
        #expect(abs(before.first!.value - after.first!.value) < 3)
    }
}
