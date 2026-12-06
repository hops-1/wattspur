import Foundation
import Testing
@testable import WattspurCore

/// What the navigation shows along a planned tour (B-375). All lines are made up.
@Suite("Route guidance")
struct RouteGuidanceTests {
    typealias Spot = MadeUpRoute.Spot

    /// 300 m north, left, 50 m west, right, 600 m north.
    static let twoTurns = MadeUpRoute.along(MadeUpRoute.legs([(300, -90), (50, 90)], last: 600))
    /// A square of 400 m sides that ends where it starts.
    static let loop = MadeUpRoute.along([Spot(0, 0), Spot(0, 400), Spot(400, 400), Spot(400, 0), Spot(0, 0)])
    /// 2 km straight north.
    static let straight = MadeUpRoute.along([Spot(0, 0), Spot(0, 2000)])

    private static func guidance(_ spots: [Spot]) -> RouteGuidance {
        RouteGuidance(points: MadeUpRoute.points(spots))
    }

    private static func ride(_ guidance: inout RouteGuidance, _ spots: [Spot]) -> [RouteGuidance.Display] {
        spots.map { spot in
            guidance.update(latitude: spot.point.latitude, longitude: spot.point.longitude)
            return guidance.display
        }
    }

    private static func next(_ display: RouteGuidance.Display) -> RouteGuidance.Next? {
        if case .onRoute(let next) = display.stage { next } else { nil }
    }

    @Test("The hint counts down to the turn and gives way to the next one just behind it")
    func hintsInTime() throws {
        var guidance = Self.guidance(Self.twoTurns)
        let early = try #require(Self.next(Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 100)])).last!))
        #expect(early.hint == RouteGuidance.Hint(kind: .normal, direction: .left))
        #expect(abs(early.metres - 200) < 5)
        // The right turn follows 50 m behind the left one: shown as “then”.
        #expect(early.then == RouteGuidance.Hint(kind: .normal, direction: .right))

        let atTurn = try #require(Self.next(Self.ride(&guidance, MadeUpRoute.along([Spot(0, 110), Spot(0, 300)])).last!))
        #expect(atTurn.hint.direction == .left && atTurn.metres < 5, "still shown at the junction")

        let after = try #require(Self.next(Self.ride(&guidance, MadeUpRoute.along([Spot(-5, 300), Spot(-30, 300)])).last!))
        #expect(after.hint.direction == .right)
        #expect(abs(after.metres - 20) < 5)
        #expect(after.then == nil)

        let rest = Self.ride(&guidance, MadeUpRoute.along([Spot(-40, 300), Spot(-50, 300), Spot(-50, 500)])).last!
        #expect(rest.stage == .onRoute(nil), "no turn left")
        #expect(abs(rest.remaining - 400) < 10)
    }

    @Test("A turn further than 100 m behind the shown one is not announced with it")
    func farApart() throws {
        var guidance = Self.guidance(MadeUpRoute.along(MadeUpRoute.legs([(300, -90), (150, 90)], last: 300)))
        let display = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 100)])).last!
        #expect(try #require(Self.next(display)).then == nil)
    }

    @Test("Before the line: the distance to it and the whole tour; off it: the rest from where it was left")
    func approachingAndOff() throws {
        var guidance = Self.guidance(Self.straight)
        #expect(guidance.display.stage == .approaching(metresToRoute: nil))
        let away = Self.ride(&guidance, [Spot(-350, 0)]).last!
        guard case .approaching(let distance?) = away.stage else { Issue.record("\(away.stage)"); return }
        #expect(abs(distance - 350) < 2)
        #expect(away.remaining == away.length)

        Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 500)]))
        let off = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 500), Spot(90, 500)])).last!
        guard case .offRoute(let metres?) = off.stage else { Issue.record("\(off.stage)"); return }
        #expect(abs(metres - 90) < 3)
        #expect(abs(off.remaining - 1500) < 40)
        let back = Self.ride(&guidance, MadeUpRoute.along([Spot(10, 510), Spot(0, 600)])).last!
        #expect(back.stage == .onRoute(nil))
    }

    @Test("Off the line the way back points to the nearest place still ahead, as the crow flies")
    func wayBack() throws {
        var guidance = Self.guidance(Self.straight)
        #expect(guidance.display.back == nil)
        Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 500)]))
        // 90 m east of the line: the line lies to the west.
        let east = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 500), Spot(90, 500)])).last!
        let west = try #require(east.back)
        #expect(abs(west.bearing - 270) < 3)
        #expect(west.metres == 90)
        #expect(west.compass == .west)
        // Gone on to the north-east: the place ahead is north-west of the position.
        let ahead = try #require(Self.ride(&guidance, MadeUpRoute.along([Spot(90, 500), Spot(90, 700)])).last!.back)
        #expect(abs(ahead.bearing - 270) < 3, "nearest is abeam, not behind")
        #expect(ahead.metres == 90)
        // Back on the line the way back is gone.
        let on = Self.ride(&guidance, MadeUpRoute.along([Spot(10, 710), Spot(0, 800)])).last!
        #expect(on.back == nil)
    }

    @Test("A ride that left the line to the west is shown the way east")
    func wayBackWest() throws {
        var guidance = Self.guidance(Self.straight)
        Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 300)]))
        let off = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 300), Spot(-60, 300), Spot(-60, 240)])).last!
        let back = try #require(off.back)
        #expect(back.compass == .east || back.compass == .northEast)
        #expect(back.bearing > 45 && back.bearing < 100)
        // Never behind the line start: the place is not before the one left, within the slack.
        #expect(back.target.latitude >= MadeUpRoute.points([Spot(0, 270)])[0].latitude - 1e-7)
    }

    @Test("The destination is reached at the end and stays reached")
    func arrival() {
        var guidance = Self.guidance(Self.straight)
        let before = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 1940)]))
        #expect(before.allSatisfy { $0.stage != .arrived })
        let end = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 1950), Spot(0, 1965)])).last!
        #expect(end.stage == .arrived && end.remaining == 0)
        #expect(abs(end.length - 2000) < 2)
        let later = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 1960), Spot(300, 1000)])).last!
        #expect(later.stage == .arrived)
    }

    @Test("A loop is not reached where it starts, only after riding it")
    func loop() {
        var guidance = Self.guidance(Self.loop)
        let start = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 200)]))
        #expect(start.allSatisfy { $0.stage != .arrived })
        let around = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 200), Spot(0, 400), Spot(400, 400), Spot(400, 0),
                                                             Spot(100, 0)]))
        #expect(around.allSatisfy { $0.stage != .arrived })
        #expect(Self.ride(&guidance, MadeUpRoute.along([Spot(100, 0), Spot(0, 0)])).last?.stage == .arrived)
    }

    @Test("Joining just before the end does not reach it at once")
    func joinAtTheEnd() {
        var guidance = Self.guidance(Self.straight)
        let states = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 1900), Spot(0, 2000)]))
        #expect(states.allSatisfy { $0.stage != .arrived })
        // Joining further back and riding to the end does.
        var other = Self.guidance(Self.straight)
        #expect(Self.ride(&other, MadeUpRoute.along([Spot(0, 1500), Spot(0, 2000)])).last?.stage == .arrived)
    }

    @Test("A short tour is reached after half of it")
    func short() {
        var guidance = Self.guidance(MadeUpRoute.along([Spot(0, 0), Spot(0, 150)]))
        #expect(Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 150)])).last?.stage == .arrived)
    }

    @Test("The ascent left starts at the tour's own figure and falls to 0")
    func ascent() throws {
        let spots = MadeUpRoute.along([Spot(0, 0), Spot(0, 2000)], every: 50)
        // 100 m up in the first half, level in the second.
        var points = MadeUpRoute.points(spots)
        for index in points.indices { points[index].altitude = 200 + min(spots[index].north, 1000) / 10 }
        let tour = PlannedTour(name: nil, points: points, source: .gpx)
        let total = try #require(tour.ascent)
        var guidance = RouteGuidance(points: points)
        #expect(guidance.display.remainingAscent == total)
        let half = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 500)])).last!
        #expect(abs(try #require(half.remainingAscent) - total / 2) <= 4)
        let top = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 500), Spot(0, 1500)])).last!
        #expect(try #require(top.remainingAscent) <= 1)
        let end = Self.ride(&guidance, MadeUpRoute.along([Spot(0, 1500), Spot(0, 2000)])).last!
        #expect(end.remainingAscent == 0)
    }

    @Test("A tour without heights shows no ascent")
    func noHeights() {
        #expect(Self.guidance(Self.straight).display.remainingAscent == nil)
    }

    @Test("Replaying the positions gives the same state, as after a continued recording")
    func replay() {
        let ride = MadeUpRoute.along([Spot(0, 0), Spot(0, 300), Spot(-50, 300), Spot(-50, 450)])
        var live = Self.guidance(Self.twoTurns)
        Self.ride(&live, ride)
        var again = Self.guidance(Self.twoTurns)
        Self.ride(&again, ride)
        #expect(live == again)
    }

    @Test("Distances on the screen go in steps")
    func shownMetres() {
        #expect([0, 3, 47, 99, 104, 346, 520, 980].map { RouteGuidance.shownMetres($0) }
                == [0, 5, 45, 100, 100, 350, 500, 1000])
    }
}

/// The tour in a recording and its log (B-375, B-383).
@Suite("Recording with a planned tour")
struct RecordedTourTests {
    static let start = Date(timeIntervalSince1970: 1_800_000_000)
    static let points = MadeUpRoute.points([MadeUpRoute.Spot(0, 0), MadeUpRoute.Spot(0, 400), MadeUpRoute.Spot(200, 400)])
    static let tour = RecordedTour(id: UUID(), name: "Erfundene Runde", points: points)

    private static func log(_ events: [RecordingLog.Event]) -> Data {
        events.reduce(into: Data()) { $0 += RecordingLog.line($1) }
    }

    @Test("The log keeps the tour with its line")
    func logged() throws {
        let data = Self.log([.start(Self.start), .device(.without(.motorcycle)), .tour(Self.tour)])
        let recording = try #require(RecordingLog.replay(data))
        #expect(recording.tour == Self.tour && recording.navigationTour == Self.tour)
        #expect(recording.navigationTour?.points == Self.points)
        #expect(recording.vehicle == .motorcycle)
    }

    @Test("“End Navigation” keeps the tour for the saved ride, without navigating")
    func ended() throws {
        let data = Self.log([.start(Self.start), .tour(Self.tour), .endNavigation])
        let recording = try #require(RecordingLog.replay(data))
        #expect(recording.tour?.id == Self.tour.id && recording.navigationTour == nil)
    }

    @Test("A tour line that cannot be read leaves the recording without navigation")
    func unreadable() throws {
        var data = Self.log([.start(Self.start)])
        data += Data(#"{"tour":{"_0":{"id":"broken"#.utf8) + Data([0x0A])
        data += Self.log([.pause])
        let recording = try #require(RecordingLog.replay(data))
        #expect(recording.tour == nil && recording.navigationTour == nil && recording.isPaused)

        // A readable line with bytes that are no points: no navigation either.
        var broken = Self.tour
        broken.line = Data([9, 1, 2])
        let other = try #require(RecordingLog.replay(Self.log([.start(Self.start), .tour(broken)])))
        #expect(other.navigationTour == nil && other.tour?.id == broken.id)
    }

    @Test("A recording without a tour has no navigation")
    func without() {
        let recording = RideRecording(startDate: Self.start, device: .without(.bike))
        #expect(recording.tour == nil && recording.navigationTour == nil)
    }
}

/// The device “Navigate” starts with (B-375).
@Suite("Device for navigating")
struct NavigationDeviceTests {
    static let gravel = RideExchange.Bike(id: UUID(), name: "Gravel", kind: "gravel", color: "red", isEbike: false, isArchived: false)
    static let car = RideExchange.Bike(id: UUID(), name: "Auto", kind: "car", color: "blue", isEbike: false, isArchived: false)
    static let moto = RideExchange.Bike(id: UUID(), name: "Maschine", kind: "motorcycle", color: "teal", isEbike: false, isArchived: false)
    static let oldMoto = RideExchange.Bike(id: UUID(), name: "Alte", kind: "motorcycle", color: "pink", isEbike: false, isArchived: true)
    static let devices = [gravel, car, moto, oldMoto]

    private static func device(_ kind: BikeKind, last: RecordingDevice? = nil, lastOfSport: RecordingDevice? = nil,
                               lastRide: RecordingDevice? = nil) -> RecordingDevice {
        RecordingDevice.navigating(kind, last: last, lastOfSport: lastOfSport, lastRide: lastRide, devices: devices,
                                   activeID: moto.id)
    }

    @Test("A car tour takes the car used last, else a car without a device (B-403)")
    func carTour() {
        let car = RecordingDevice(bikeID: Self.car.id, kind: .car)
        let moto = RecordingDevice(bikeID: Self.moto.id, kind: .motorcycle)
        #expect(Self.device(.car, last: car) == car)
        #expect(Self.device(.car, last: moto, lastOfSport: moto, lastRide: car) == car)
        #expect(Self.device(.car, last: .without(.car), lastRide: car) == .without(.car))
        // Never used, even with a car among the devices: without one.
        #expect(Self.device(.car, last: moto, lastOfSport: moto) == .without(.car))
        // A deleted car does not count.
        let gone = RecordingDevice(bikeID: UUID(), kind: .car)
        #expect(Self.device(.car, last: gone, lastRide: gone) == .without(.car))
    }

    @Test("A bicycle tour starts with a bicycle, also right after a car ride")
    func bicycleTour() {
        let car = RecordingDevice(bikeID: Self.car.id, kind: .car)
        #expect(Self.device(.bike, last: car).bikeID == Self.gravel.id)
        #expect(Self.device(.bike, last: car, lastOfSport: .without(.bike)) == .without(.bike))
    }

    @Test("A motorcycle tour takes the motorcycle used last, else a motorcycle without a device")
    func motorcycleTour() {
        let moto = RecordingDevice(bikeID: Self.moto.id, kind: .motorcycle)
        let car = RecordingDevice(bikeID: Self.car.id, kind: .car)
        #expect(Self.device(.motorcycle, last: moto) == moto)
        #expect(Self.device(.motorcycle, last: car, lastOfSport: car, lastRide: moto) == moto)
        #expect(Self.device(.motorcycle, last: .without(.motorcycle), lastRide: moto) == .without(.motorcycle))
        // Never used, even with a motorcycle among the devices: without one.
        #expect(Self.device(.motorcycle, last: car, lastOfSport: car) == .without(.motorcycle))
        // An archived motorcycle does not count.
        let old = RecordingDevice(bikeID: Self.oldMoto.id, kind: .motorcycle)
        #expect(Self.device(.motorcycle, last: old, lastRide: old) == .without(.motorcycle))
    }
}
