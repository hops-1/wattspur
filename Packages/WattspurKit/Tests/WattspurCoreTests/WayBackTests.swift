import Foundation
import Testing
@testable import WattspurCore

/// The way back to a tour and when it is searched (B-415), on invented streets: places in metres
/// east and north, as in `MadeUpRoute`.
struct WayBackTests {
    typealias Spot = MadeUpRoute.Spot

    private func street(_ spots: Spot..., oneWay: Bool = false) -> RoadLine {
        let size = pow(2, Double(RoadTile.zoom)) * RoadTile.extent
        return RoadLine(points: spots.map { spot in
            let place = spot.point, latitude = place.latitude * .pi / 180
            return SIMD2((place.longitude + 180) / 360 * size, (1 - asinh(tan(latitude)) / .pi) / 2 * size)
        }, direction: oneWay ? 1 : 0)
    }

    private func wayBack(_ streets: [RoadLine], tour: [Spot]) -> WayBack {
        WayBack(graph: RoadNetwork.graph(streets), tour: MadeUpRoute.points(tour))
    }

    private func isClose(_ point: PlannedTour.Point?, _ spot: Spot, within metres: Double = 15) -> Bool {
        guard let point else { return false }
        let other = spot.point
        return GPXGeo.distance(point.latitude, point.longitude, other.latitude, other.longitude) <= metres
    }

    /// A tour heading east along one street, with a side street north.
    private let tour = [Spot(0, 0), Spot(1000, 0)]
    private var main: RoadLine { street(Spot(0, 0), Spot(1000, 0)) }

    @Test func leadsDownTheSideStreet() throws {
        let back = wayBack([main, street(Spot(300, 0), Spot(300, 200))], tour: tour)
        let path = try #require(back.path(from: Spot(303, 200).point, leftAt: 300))
        #expect(abs(path.metres - 200) < 15)
        #expect(abs(path.rejoinAlong - 300) < 20)
        #expect(isClose(path.points.first, Spot(300, 200)))
        #expect(isClose(path.points.last, Spot(300, 0)))
    }

    @Test func doesNotLeadBackBehindThePlaceLeft() throws {
        let back = wayBack([main, street(Spot(300, 0), Spot(300, 200))], tour: tour)
        let path = try #require(back.path(from: Spot(300, 200).point, leftAt: 600))
        // Down the side street and on along the tour to where it was left.
        #expect(path.rejoinAlong >= 570)
        #expect(abs(path.metres - 470) < 30)
    }

    @Test(arguments: [(400.0, true), (900.0, false)])
    func cutsTheTourShortOnlyWhenThatPays(_ around: Double, _ takesTheShortcutBack: Bool) throws {
        // From the side street one way leads back near the place left, after a detour, another
        // straight ahead onto the tour 500 m further on.
        let detour = street(Spot(100, 100), Spot(100 - around / 2, 100), Spot(100 - around / 2, 0), Spot(100, 0))
        let ahead = street(Spot(100, 100), Spot(600, 100), Spot(600, 0))
        let back = wayBack([main, detour, ahead], tour: [Spot(-500, 0), Spot(1000, 0)])
        let path = try #require(back.path(from: Spot(100, 100).point, leftAt: 600))
        #expect((path.rejoinAlong < 800) == takesTheShortcutBack)
    }

    @Test func keepsToTheDirectionOfAOneWayStreet() throws {
        let north = street(Spot(300, 0), Spot(300, 200), oneWay: true)
        let around = street(Spot(300, 200), Spot(500, 200), Spot(500, 0))
        let back = wayBack([main, north, around], tour: tour)
        let path = try #require(back.path(from: Spot(300, 150).point, leftAt: 300))
        #expect(path.points.contains { isClose($0, Spot(500, 0)) })
    }

    @Test func aDeadEndLeadsNowhere() {
        let apart = street(Spot(300, 100), Spot(300, 300))
        let back = wayBack([main, apart], tour: tour)
        #expect(back.path(from: Spot(300, 200).point, leftAt: 300) == nil)
    }

    @Test func aWayCrossingTheTourWithoutMeetingItIsNoGoal() {
        var bridge = street(Spot(500, -200), Spot(500, 200))
        bridge.layer = 1
        bridge.isStructure = true
        let back = wayBack([main, bridge], tour: tour)
        #expect(back.path(from: Spot(500, 150).point, leftAt: 300) == nil)
    }

    @Test func aLoopIsRejoinedAhead() throws {
        let loop = [Spot(0, 0), Spot(400, 0), Spot(400, 400), Spot(0, 400), Spot(0, 0)]
        let back = wayBack([street(Spot(0, 0), Spot(400, 0), Spot(400, 400), Spot(0, 400), Spot(0, 0)),
                            street(Spot(200, 400), Spot(200, 250))], tour: loop)
        // Left on the third side: the start of the loop lies behind, though it is the same street.
        let path = try #require(back.path(from: Spot(200, 250).point, leftAt: 1000))
        #expect(abs(path.rejoinAlong - 1000) < 30)
    }

    @Test func withoutWaysNearThereIsNoPath() {
        #expect(wayBack([], tour: tour).path(from: Spot(0, 100).point, leftAt: 0) == nil)
        #expect(wayBack([main], tour: tour).path(from: Spot(300, 200).point, leftAt: 0) == nil)
        #expect(wayBack([main], tour: []).path(from: Spot(300, 0).point, leftAt: 0) == nil)
    }

    @Test func startsAlongTheStreetTheRiderIsOn() throws {
        // Half way up a long side street: from there, not from its end.
        let back = wayBack([main, street(Spot(300, 0), Spot(300, 800))], tour: tour)
        let path = try #require(back.path(from: Spot(310, 400).point, leftAt: 300))
        #expect(abs(path.metres - 400) < 20)
    }

    // MARK: - When to search

    private var path: WayBack.Path {
        WayBack.Path(points: [Spot(300, 200).point, Spot(300, 0).point], metres: 200, rejoinAlong: 300)
    }

    @Test func searchesOnceAndAgainOnlyAfterStraying() {
        var tracker = WayBackTracker()
        let search = tracker.update(position: Spot(300, 200).point, isOff: true)
        #expect(search != nil)
        #expect(tracker.update(position: Spot(300, 100).point, isOff: true) == nil)   // still searching
        tracker.found(path, for: search ?? 0)
        #expect(tracker.update(position: Spot(310, 100).point, isOff: true) == nil)   // on the path
        #expect(tracker.update(position: Spot(360, 100).point, isOff: true) != nil)
        #expect(tracker.path != nil)   // the old one stays until the new one is there
    }

    @Test func backOnTheTourEverythingIsForgotten() {
        var tracker = WayBackTracker()
        let search = tracker.update(position: Spot(300, 200).point, isOff: true) ?? 0
        #expect(tracker.update(position: Spot(300, 0).point, isOff: false) == nil)
        tracker.found(path, for: search)
        #expect(tracker.path == nil)
    }

    @Test func aLateResultOfAnEarlierSearchIsDropped() {
        var tracker = WayBackTracker()
        let first = tracker.update(position: Spot(300, 200).point, isOff: true) ?? 0
        _ = tracker.update(position: Spot(300, 0).point, isOff: false)
        let second = tracker.update(position: Spot(300, 200).point, isOff: true) ?? 0
        tracker.found(path, for: first)
        #expect(tracker.path == nil)
        tracker.found(path, for: second)
        #expect(tracker.path == path)
    }

    @Test func afterNoResultItWaitsForSomeRiding() {
        var tracker = WayBackTracker()
        let search = tracker.update(position: Spot(300, 200).point, isOff: true) ?? 0
        tracker.found(nil, for: search)
        #expect(tracker.update(position: Spot(310, 200).point, isOff: true) == nil)
        #expect(tracker.update(position: Spot(340, 200).point, isOff: true) != nil)
    }

    @Test func showsWhatIsLeftOfThePath() throws {
        var tracker = WayBackTracker()
        #expect(tracker.rest(from: Spot(300, 100).point) == nil)
        tracker.found(path, for: tracker.update(position: Spot(300, 200).point, isOff: true) ?? 0)
        let rest = try #require(tracker.rest(from: Spot(305, 80).point))
        #expect(abs(rest.metres - 80) < 2)
        #expect(rest.points.count == 2)
    }

    @Test func theGuidanceSaysWhereTheTourWasLeft() {
        var guidance = RouteGuidance(points: MadeUpRoute.points(MadeUpRoute.along(tour)))
        for east in stride(from: 0.0, through: 300, by: 10) {
            guidance.update(latitude: Spot(east, 0).point.latitude, longitude: Spot(east, 0).point.longitude)
        }
        #expect(guidance.leftAt == nil)
        guidance.update(latitude: Spot(300, 80).point.latitude, longitude: Spot(300, 80).point.longitude)
        #expect(abs((guidance.leftAt ?? 0) - 300) < 20)
    }
}
