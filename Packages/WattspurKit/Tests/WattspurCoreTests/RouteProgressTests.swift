import Foundation
import Testing
@testable import WattspurCore

/// The place of a ride on the line of a planned tour (B-375). All lines are made up.
@Suite("Route progress")
struct RouteProgressTests {
    typealias Spot = MadeUpRoute.Spot

    /// 2 km straight north.
    static let straight = [Spot(0, 0), Spot(0, 2000)]
    /// A square of 400 m sides that ends where it starts.
    static let loop = [Spot(0, 0), Spot(0, 400), Spot(400, 400), Spot(400, 0), Spot(0, 0)]
    /// 600 m out and the same road back.
    static let outAndBack = [Spot(0, 0), Spot(0, 600), Spot(0, 0)]
    /// 500 m north, 15 m east, 500 m south: two paths close together.
    static let closePaths = [Spot(0, 0), Spot(0, 500), Spot(15, 500), Spot(15, 0)]

    /// Every update of a ride along the line stays on it, never goes back and never leaps.
    private func expectSteady(_ states: [RouteProgress], step: Double = 20,
                              sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(states.allSatisfy { $0.state == .onRoute }, sourceLocation: sourceLocation)
        let distances = states.compactMap(\.distanceAlong)
        #expect(distances.count == states.count, sourceLocation: sourceLocation)
        for (a, b) in zip(distances, distances.dropFirst()) {
            #expect(b >= a && b - a <= step, "from \(a) to \(b)", sourceLocation: sourceLocation)
        }
    }

    @Test("Riding along the line gives the distance, the rest and the place on it")
    func alongTheLine() throws {
        var progress = RouteProgress(corners: Self.straight)
        #expect(progress.state == .approaching)
        #expect(progress.distanceFromRoute == nil && progress.distanceAlong == nil && progress.placeOnRoute == nil)
        #expect(abs(progress.length - 2000) < 2)

        let states = progress.ride(MadeUpRoute.noisy(MadeUpRoute.along([Spot(0, 0), Spot(0, 700)]), by: 6))
        expectSteady(states)
        #expect(abs(try #require(progress.distanceAlong) - 700) < 8)
        #expect(abs(progress.remaining - 1300) < 10)
        #expect(abs(try #require(progress.distanceFromRoute) - 6) < 2)
        let place = try #require(progress.placeOnRoute)
        #expect(abs(place.longitude - 9) < 0.000_001)
    }

    @Test("Off the line from 40 m, back on it only within 25 m")
    func hysteresis() throws {
        var progress = RouteProgress(corners: Self.straight)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 300)]))
        progress.update(Spot(35, 310))
        #expect(progress.state == .onRoute)
        progress.update(Spot(45, 320))
        #expect(progress.state == .offRoute)
        #expect(abs(try #require(progress.distanceFromRoute) - 45) < 1)
        #expect(abs(try #require(progress.distanceAlong) - 310) < 2, "stays where the line was left")
        progress.update(Spot(32, 330))
        #expect(progress.state == .offRoute)
        progress.update(Spot(20, 340))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 340) < 2)
    }

    @Test("Away from the tour it is approaching, with the distance to it")
    func approaching() throws {
        var progress = RouteProgress(corners: Self.straight)
        progress.update(Spot(-350, 0))
        #expect(progress.state == .approaching)
        #expect(progress.distanceAlong == nil)
        #expect(abs(try #require(progress.distanceFromRoute) - 350) < 3)
        #expect(progress.remaining == progress.length)

        progress.ride(MadeUpRoute.along([Spot(-350, 0), Spot(0, 0), Spot(0, 200)]))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 200) < 3)
    }

    @Test("A loop starts at its start, not at its end, and is ridden through to the end")
    func loop() throws {
        var progress = RouteProgress(corners: Self.loop)
        progress.update(Spot(3, -2))
        #expect(try #require(progress.distanceAlong) < 10)

        let states = progress.ride(MadeUpRoute.noisy(MadeUpRoute.along(Self.loop), by: 5))
        expectSteady(states)
        #expect(progress.remaining < 10)
    }

    @Test("Standing at the start of a loop, a restless GPS does not jump to its end")
    func restlessStart() {
        var progress = RouteProgress(corners: Self.loop)
        for spot in [Spot(0, 0), Spot(8, 2), Spot(-6, -4), Spot(15, 1), Spot(2, 0), Spot(18, -3), Spot(-2, 6)] {
            progress.update(spot)
            #expect(progress.state == .onRoute)
            #expect((progress.distanceAlong ?? .infinity) < 30, "at \(spot)")
        }
    }

    @Test("The same road out and back counts one way after the other")
    func doubledStretch() {
        var progress = RouteProgress(corners: Self.outAndBack)
        let states = progress.ride(MadeUpRoute.noisy(MadeUpRoute.along(Self.outAndBack), by: 4))
        expectSteady(states, step: 30)
        #expect(progress.remaining < 10)
    }

    @Test("A circuit ridden twice counts its first lap first")
    func twoLaps() {
        let twice = Self.loop + Self.loop.dropFirst()
        var progress = RouteProgress(corners: twice)
        expectSteady(progress.ride(MadeUpRoute.along(twice)))
        #expect(progress.remaining < 10)

        var joined = RouteProgress(corners: twice)
        joined.ride(MadeUpRoute.along([Spot(200, 400), Spot(400, 400), Spot(400, 300)]))
        #expect(abs((joined.distanceAlong ?? 0) - 900) < 10)
    }

    @Test("Paths close together do not make the place jump to the other one")
    func closeTogether() {
        var progress = RouteProgress(corners: Self.closePaths)
        // Always 10 m towards the other path, so that one is the nearer line.
        var states = progress.ride(MadeUpRoute.along([Spot(10, 0), Spot(10, 440)]))
        expectSteady(states)
        #expect(abs((progress.distanceAlong ?? 0) - 440) < 5)
        states = progress.ride(MadeUpRoute.along([Spot(0, 450), Spot(0, 500), Spot(15, 500), Spot(5, 480), Spot(5, 0)]))
        #expect(states.allSatisfy { $0.state == .onRoute })
        #expect(progress.remaining < 10)
    }

    @Test("A U-turn at a single point is ridden through")
    func uTurn() throws {
        let line = [Spot(0, 0), Spot(0, 400), Spot(6, 0)]
        var progress = RouteProgress(corners: line)
        let states = progress.ride(MadeUpRoute.along(line))
        #expect(states.allSatisfy { $0.state == .onRoute })
        let distances = states.compactMap(\.distanceAlong)
        #expect(distances == distances.sorted())
        #expect(abs(try #require(progress.distanceAlong) - progress.length) < 10)
    }

    @Test("Joining in the middle searches the whole line")
    func joinInTheMiddle() throws {
        var progress = RouteProgress(corners: Self.loop)
        progress.update(Spot(410, 200))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 1000) < 5)
        expectSteady(progress.ride(MadeUpRoute.along([Spot(400, 200), Spot(400, 0), Spot(200, 0)])))
        #expect(abs(progress.remaining - 200) < 5)
    }

    @Test("Joining a doubled stretch on the way back finds the way back")
    func joinOnTheWayBack() throws {
        var progress = RouteProgress(corners: Self.outAndBack)
        progress.update(Spot(0, 400))
        #expect(abs(try #require(progress.distanceAlong) - 400) < 5, "the way out until proven otherwise")
        let states = progress.ride(MadeUpRoute.along([Spot(0, 390), Spot(0, 200)]))
        #expect(abs(try #require(progress.distanceAlong) - 1000) < 5)
        // Settled soon, and on the way back from then on.
        expectSteady(Array(states.dropFirst(5)))
    }

    @Test("Crossing a later stretch on the way to the start does not join there for good")
    func crossingOnTheWayThere() throws {
        // North, then east, then south, then west across its first stretch, 200 m up.
        let line = [Spot(0, 0), Spot(0, 400), Spot(400, 400), Spot(400, 200), Spot(-100, 200)]
        var progress = RouteProgress(corners: line)
        progress.update(Spot(200, 230))
        #expect(progress.state == .approaching)
        progress.update(Spot(200, 200))
        #expect(progress.state == .onRoute, "crossing it looks like joining")
        progress.ride(MadeUpRoute.along([Spot(200, 190), Spot(200, 100)]))
        #expect(progress.state == .approaching)
        #expect(progress.distanceAlong == nil)
        progress.ride(MadeUpRoute.along([Spot(200, 100), Spot(0, 0), Spot(0, 150)]))
        #expect(abs(try #require(progress.distanceAlong) - 150) < 5)
    }

    @Test("Coming to a loop along its last stretch finds the start again")
    func alongTheLastStretch() throws {
        var progress = RouteProgress(corners: Self.loop)
        // Joins 150 m before the end and rides past the start onto the first stretch.
        progress.ride(MadeUpRoute.along([Spot(150, 0), Spot(0, 0)]))
        #expect(abs(try #require(progress.distanceAlong) - 1600) < 10)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 200)]))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 200) < 5)
    }

    @Test("A shortcut off the tour is found again far ahead once it is ridden along")
    func shortcut() throws {
        var progress = RouteProgress(corners: Self.loop)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 200)]))
        // Straight across the square to the third side.
        let across = progress.ride(MadeUpRoute.along([Spot(10, 200), Spot(390, 200)]))
        #expect(across.dropFirst(5).dropLast(3).allSatisfy { $0.state == .offRoute })
        let joined = progress.ride(MadeUpRoute.along([Spot(400, 200), Spot(400, 100)]))
        #expect(joined.first?.state == .offRoute, "not before it was ridden along")
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 1100) < 5)
        #expect(abs(progress.remaining - 500) < 5)
    }

    @Test("Crossing a later stretch off the tour moves nothing")
    func crossingOffTheTour() throws {
        var progress = RouteProgress(corners: Self.loop)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 200)]))
        // East past the third side and on.
        progress.ride(MadeUpRoute.along([Spot(10, 200), Spot(600, 200)]))
        #expect(progress.state == .offRoute)
        #expect(abs(try #require(progress.distanceAlong) - 200) < 35)
        #expect(abs(try #require(progress.distanceFromRoute) - 200) < 5, "to the nearest stretch ahead")
    }

    @Test("Back the way it came, then on again")
    func turningBack() throws {
        var progress = RouteProgress(corners: Self.straight)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 600)]))
        progress.ride(MadeUpRoute.along([Spot(0, 590), Spot(0, 300)]))
        #expect(progress.state == .offRoute)
        #expect(abs(try #require(progress.distanceAlong) - 600) < 5)
        #expect(abs(try #require(progress.distanceFromRoute) - 270) < 5, "to what is still to ride")
        progress.ride(MadeUpRoute.along([Spot(0, 300), Spot(0, 650)]))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 650) < 5)
    }

    @Test("A gap in the positions, as in a tunnel, is bridged at once")
    func tunnel() throws {
        var progress = RouteProgress(corners: Self.straight)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 200)]))
        progress.update(Spot(0, 1700))
        #expect(progress.state == .onRoute)
        #expect(abs(try #require(progress.distanceAlong) - 1700) < 5)
    }

    @Test("A stub of the planning that nobody rides is passed")
    func unriddenStub() {
        let line = [Spot(0, 0), Spot(0, 300), Spot(50, 300), Spot(0, 300), Spot(0, 600)]
        var progress = RouteProgress(corners: line)
        progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 600)]))
        #expect(progress.state == .onRoute)
        #expect(progress.remaining < 10)
    }

    @Test("Points far apart are as good as many")
    func sparsePoints() {
        var progress = RouteProgress(corners: [Spot(0, 0), Spot(0, 400), Spot(400, 400)])
        expectSteady(progress.ride(MadeUpRoute.along([Spot(0, 0), Spot(0, 400), Spot(400, 400)], every: 8)))
        #expect(progress.remaining < 5)
    }

    @Test("The same positions again bring a new progress to the same place")
    func replay() {
        let ridden = MadeUpRoute.along([Spot(300, 100), Spot(0, 0), Spot(0, 400), Spot(100, 400)])
        var first = RouteProgress(corners: Self.loop), second = RouteProgress(corners: Self.loop)
        first.ride(ridden)
        second.ride(ridden)
        #expect(first == second)
    }

    @Test("A line without two points leads nowhere", arguments: [0, 1])
    func tooShort(count: Int) {
        var progress = RouteProgress(corners: Array(Self.straight.prefix(count)))
        progress.update(Spot(0, 0))
        progress.update(latitude: .nan, longitude: 9)
        #expect(progress.state == .approaching)
        #expect(progress.distanceAlong == nil && progress.placeOnRoute == nil)
        #expect(progress.length == 0 && progress.remaining == 0)
    }
}
