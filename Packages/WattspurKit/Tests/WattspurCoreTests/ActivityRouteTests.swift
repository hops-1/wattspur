import Foundation
import Testing
@testable import WattspurCore

/// What the Live Activity shows of the tour (B-376). All lines are made up.
@Suite("Activity route")
struct ActivityRouteTests {
    typealias Spot = MadeUpRoute.Spot

    private static func display(_ guidance: inout RouteGuidance, _ spots: [Spot]) -> RouteGuidance.Display {
        for spot in spots { guidance.update(latitude: spot.point.latitude, longitude: spot.point.longitude) }
        return guidance.display
    }

    private static let left = RouteGuidance.Hint(kind: .normal, direction: .left)
    private static let right = RouteGuidance.Hint(kind: .normal, direction: .right)

    @Test("Each stage of the navigation becomes the matching phase")
    func phases() throws {
        var guidance = RouteGuidance(points: MadeUpRoute.points(RouteGuidanceTests.straight))
        // Not on the line yet: only the rest.
        let approaching = ActivityRoute(Self.display(&guidance, [Spot(-350, 0)]))
        #expect(approaching.phase == .remaining && approaching.hint == nil && approaching.metres == nil)
        #expect(approaching.remaining == 2000)

        // On the line without a turn left.
        let on = ActivityRoute(Self.display(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 500)])))
        #expect(on.phase == .remaining)
        #expect(on.remaining == 1500)

        // Off it: how far.
        let off = ActivityRoute(Self.display(&guidance, MadeUpRoute.along([Spot(0, 500), Spot(90, 500)])))
        #expect(off.phase == .off && off.hint == nil)
        #expect(abs(try #require(off.metres) - 90) <= 5)

        // At the end.
        var finish = RouteGuidance(points: MadeUpRoute.points(RouteGuidanceTests.straight))
        _ = Self.display(&finish, MadeUpRoute.along([Spot(0, 0), Spot(0, 1940)]))
        let arrived = ActivityRoute(Self.display(&finish, MadeUpRoute.along([Spot(0, 1950), Spot(0, 1965)])))
        #expect(arrived.phase == .arrived && arrived.remaining == 0)
    }

    @Test("A turn ahead gives the hint, the distance as the screen shows it and the turn behind it")
    func turn() throws {
        var guidance = RouteGuidance(points: MadeUpRoute.points(RouteGuidanceTests.twoTurns))
        let route = ActivityRoute(Self.display(&guidance, MadeUpRoute.along([Spot(0, 0), Spot(0, 100)])))
        #expect(route.phase == .turn)
        #expect(route.hint == Self.left)
        #expect(route.then == Self.right)
        // About 200 m to the turn, in steps of 10 m.
        let metres = try #require(route.metres)
        #expect(abs(metres - 200) <= 10 && metres % 10 == 0)
        #expect(route.remaining % 100 == 0)
    }

    @Test("The level steps are 500, 200, 50 m and the turn itself")
    func levels() {
        let cases: [(Int, ActivityRoute.Level)] = [
            (1500, .far), (501, .far), (500, .within500), (201, .within500), (200, .within200),
            (51, .within200), (50, .within50), (21, .within50), (20, .now), (0, .now),
        ]
        for (metres, level) in cases {
            #expect(ActivityRoute(phase: .turn, hint: Self.left, metres: metres, remaining: 3000).level == level, "\(metres) m")
        }
        // Only a turn has a level.
        #expect(ActivityRoute(phase: .off, metres: 10, remaining: 3000).level == .far)
        #expect(ActivityRoute(phase: .remaining, remaining: 3000).level == .far)
    }

    @Test("An update is due for a new turn, another phase or a closer step, not for a closer metre")
    func needsUpdate() {
        func turn(_ metres: Int, _ hint: RouteGuidance.Hint = Self.left, then: RouteGuidance.Hint? = nil) -> ActivityRoute {
            ActivityRoute(phase: .turn, hint: hint, then: then, metres: metres, remaining: 3000)
        }
        #expect(turn(900).needsUpdate(after: nil))
        // Closer within the same step.
        #expect(!turn(850).needsUpdate(after: turn(900)))
        // 200 m is the step of the level “within 200”; 190 m is in it too.
        #expect(!turn(190).needsUpdate(after: turn(200)))
        #expect(!turn(150).needsUpdate(after: turn(190)))
        // Crossing a step.
        #expect(turn(500).needsUpdate(after: turn(550)))
        #expect(turn(200).needsUpdate(after: turn(250)))
        #expect(turn(50).needsUpdate(after: turn(60)))
        #expect(turn(15).needsUpdate(after: turn(30)))
        // A new turn, also at the same distance; the turn behind it appearing.
        #expect(turn(300, Self.right).needsUpdate(after: turn(300)))
        #expect(turn(300, then: Self.right).needsUpdate(after: turn(300)))
        // Another phase.
        let off = ActivityRoute(phase: .off, metres: 120, remaining: 3000)
        #expect(off.needsUpdate(after: turn(300)))
        #expect(!ActivityRoute(phase: .off, metres: 140, remaining: 3000).needsUpdate(after: off))
        #expect(ActivityRoute(phase: .remaining, remaining: 3000).needsUpdate(after: off))
        // The direction back to the line changes (B-378).
        let west = ActivityRoute(phase: .off, metres: 120, remaining: 3000, compass: .west)
        #expect(ActivityRoute(phase: .off, metres: 120, remaining: 3000, compass: .north).needsUpdate(after: west))
        #expect(!ActivityRoute(phase: .off, metres: 140, remaining: 3000, compass: .west).needsUpdate(after: west))
    }

    @Test("It survives the activity's storage, and a state without it reads as none")
    func coding() throws {
        let route = ActivityRoute(phase: .turn, hint: Self.left, then: RouteGuidance.Hint(kind: .uTurn, direction: .right),
                                  metres: 450, remaining: 12_300)
        let data = try JSONEncoder().encode(route)
        #expect(try JSONDecoder().decode(ActivityRoute.self, from: data) == route)
        // Only the phase and the rest: the optional values may be missing.
        let minimal = Data(#"{"phase":"remaining","remaining":900}"#.utf8)
        #expect(try JSONDecoder().decode(ActivityRoute.self, from: minimal) == ActivityRoute(phase: .remaining, remaining: 900))
    }
}
