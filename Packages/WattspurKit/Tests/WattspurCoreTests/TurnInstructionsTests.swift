import Foundation
import Testing
@testable import WattspurCore

/// The turn hints from the shape of a line, by the rule of V-26 (B-375). All lines are made up.
@Suite("Turn instructions")
struct TurnInstructionsTests {
    typealias Spot = MadeUpRoute.Spot
    typealias Turn = TurnInstructions.Turn

    private func turns(_ spots: [Spot]) -> [Turn] {
        TurnInstructions(points: MadeUpRoute.points(spots)).turns
    }

    /// The turns of a line that runs 200 m, turns as given with the metres in between, then 200 m.
    private func turns(_ degrees: [Double], apart: [Double] = []) -> [Turn] {
        let legs = degrees.enumerated().map { index, degree in
            (metres: index == 0 ? 200 : apart[index - 1], turn: degree)
        }
        return turns(MadeUpRoute.legs(legs, last: 200))
    }

    @Test("A straight line and gentle bends have no hints")
    func noHints() {
        #expect(turns([Spot(0, 0), Spot(0, 500), Spot(0, 900)]).isEmpty)
        #expect(turns([30, -30, 40], apart: [100, 100]).isEmpty)
        #expect(turns([]).isEmpty)
        #expect(turns([Spot(0, 0), Spot(0, 500)]).isEmpty)
        // A long curve of 120 degrees, 10 degrees every 20 m: never more than 20 within 25 m.
        #expect(turns([Double](repeating: 10, count: 12), apart: [Double](repeating: 20, count: 11)).isEmpty)
    }

    @Test("A right and a left turn at the corner")
    func rightAndLeft() throws {
        let right = try #require(turns([Spot(0, 0), Spot(0, 300), Spot(300, 300)]).first)
        #expect(right.direction == .right && right.kind == .normal)
        #expect(abs(right.angle - 90) < 0.5)
        #expect(abs(right.distance - 300) < 1 && right.end == right.distance)

        let left = try #require(turns([Spot(0, 0), Spot(0, 300), Spot(-300, 300)]).first)
        #expect(left.direction == .left && left.kind == .normal)
        #expect(abs(left.angle + 90) < 0.5)
    }

    @Test("A hint needs more than 45 degrees", arguments: [(40.0, 0), (44.0, 0), (46.0, 1), (50.0, 1)])
    func threshold(degrees: Double, count: Int) {
        #expect(turns([degrees]).count == count)
        #expect(turns([-degrees]).count == count)
    }

    @Test("Slight below 60, normal below 120, sharp below 155 degrees, else a U-turn", arguments: [
        (50.0, Turn.Kind.slight), (59, .slight), (61, .normal), (119, .normal), (121, .sharp), (154, .sharp),
        (156, .uTurn), (175, .uTurn),
    ])
    func kinds(degrees: Double, kind: Turn.Kind) {
        for side in [1.0, -1] {
            let found = turns([degrees * side])
            #expect(found.map(\.kind) == [kind])
            #expect(found.map(\.direction) == [side > 0 ? .right : .left])
        }
    }

    @Test("The limits of the kinds")
    func kindLimits() {
        let cases: [(Double, Turn.Kind)] = [(46, .slight), (60, .normal), (120, .sharp), (155, .uTurn), (200, .uTurn)]
        for (angle, kind) in cases {
            #expect(Turn.Kind(angle: angle) == kind && Turn.Kind(angle: -angle) == kind, "\(angle)")
        }
    }

    @Test("Small bends within 25 m add up to one turn, further apart they do not")
    func window() throws {
        let close = turns([25, 25], apart: [20])
        #expect(close.count == 1)
        let turn = try #require(close.first)
        #expect(abs(turn.angle - 50) < 0.5)
        #expect(abs(turn.distance - 200) < 1 && abs(turn.end - 220) < 1)
        #expect(turns([25, 25], apart: [40]).isEmpty)
    }

    @Test("Turns the same way are one hint up to 30 m apart")
    func mergeSameWay() {
        let one = turns([50, 50], apart: [28])
        #expect(one.map(\.kind) == [.normal])
        #expect(abs((one.first?.angle ?? 0) - 100) < 0.5)
        #expect(turns([50, 50], apart: [40]).map(\.kind) == [.slight, .slight])
    }

    @Test("A short jog gives no hint, turns further apart do")
    func jog() {
        #expect(turns([60, -60], apart: [12]).isEmpty)
        #expect(turns([60, -60], apart: [20]).map(\.direction) == [.right, .left])
        // What is left of a jog counts when it is more than 45 degrees.
        #expect(turns([130, -60], apart: [12]).map(\.kind) == [.normal])
    }

    @Test("Nearly straight points do not join two turns")
    func nearlyStraightPoints() {
        // 50 degrees, three points turning 2 degrees, 50 degrees again 72 m further on.
        let found = turns([50, 2, 2, 2, 50], apart: [18, 18, 18, 18])
        #expect(found.count == 2)
        #expect(found.allSatisfy { $0.end - $0.distance < 1 && abs($0.angle - 50) < 0.5 })
    }

    @Test("A long turn is announced where it starts")
    func longTurn() throws {
        let found = turns([Double](repeating: 20, count: 8), apart: [Double](repeating: 10, count: 7))
        #expect(found.count == 1)
        let turn = try #require(found.first)
        #expect(turn.kind == .uTurn && turn.direction == .right)
        #expect(abs(turn.distance - 200) < 1 && abs(turn.end - 270) < 1)
    }

    @Test("An out-and-back stub gives no hint, and the distances stay those of the whole line")
    func stub() throws {
        // 40 m to the side and back, then a real turn 300 m further on.
        let line = [Spot(0, 0), Spot(0, 300), Spot(40, 300), Spot(40, 302), Spot(1, 301), Spot(0, 600), Spot(200, 600)]
        let found = turns(line)
        #expect(found.count == 1)
        let turn = try #require(found.first)
        let toTheCorner = PlannedTour.distances(of: MadeUpRoute.points(line))[5]
        #expect(toTheCorner > 660, "the stub counts for the distance")
        #expect(abs(turn.distance - toTheCorner) < 0.01)
    }

    @Test("A way back longer than a stub stays, as a U-turn")
    func longOutAndBack() {
        let found = turns([Spot(0, 0), Spot(0, 300), Spot(0, 100)])
        #expect(found.map(\.kind) == [.uTurn])
        #expect(abs((found.first?.distance ?? 0) - 300) < 1)
    }

    @Test("Points close together do not look like a stub")
    func densePoints() throws {
        let found = turns(MadeUpRoute.along([Spot(0, 0), Spot(0, 150), Spot(150, 150)], every: 1))
        #expect(found.count == 1)
        let turn = try #require(found.first)
        #expect(turn.direction == .right && turn.kind == .normal)
        #expect(abs(turn.distance - 150) < 4)
    }

    @Test("Points on top of each other carry no direction")
    func doublePoints() {
        // A point 30 cm beside the line would turn it sharply twice.
        let line = [Spot(0, 0), Spot(0, 200), Spot(0.3, 200), Spot(0, 400)]
        #expect(turns(line).isEmpty)
        #expect(turns([Spot(0, 0), Spot(0, 200), Spot(0, 200), Spot(200, 200)]).map(\.kind) == [.normal])
    }

    @Test("A tiny step back before a turn does not flip its side", arguments: [0.6, 1.5, 3.0, 4.5])
    func stepBack(metres: Double) throws {
        // North to the junction, `metres` back almost the way it came, then off to the west or east (B-405).
        // The step back may drift to either side; away from the turn it used to give a U-turn the wrong way.
        for (side, drift) in [(-1.0, -0.2), (-1, 0), (-1, 0.2), (1, -0.2), (1, 0), (1, 0.2)] {
            let line = [Spot(0, 0), Spot(0, 200), Spot(drift, 200 - metres), Spot(200 * side, 200 - metres)]
            let found = turns(line)
            #expect(found.count == 1, "\(metres) m, side \(side), drift \(drift)")
            let turn = try #require(found.first)
            #expect(turn.direction == (side < 0 ? .left : .right))
            #expect(turn.kind == .normal)
            #expect(abs(turn.distance - 200) < metres + 1)
        }
    }

    @Test("A step back in several small points does not flip the side either")
    func stepBackInPoints() {
        let line = [Spot(0, 0), Spot(0, 200), Spot(0.1, 199), Spot(0.2, 198), Spot(0.3, 197), Spot(-200, 197)]
        #expect(turns(line).map(\.direction) == [.left])
        #expect(turns(line).map(\.kind) == [.normal])
    }

    @Test("A step back right after a turn does not flip its side")
    func stepBackAfterTheTurn() {
        // The turn to the west, then 0.6 m back to the east before the line goes on.
        let line = [Spot(0, 0), Spot(0, 200), Spot(-3, 200), Spot(-2.4, 200.1), Spot(-200, 200)]
        #expect(turns(line).map(\.direction) == [.left])
        #expect(turns(line).map(\.kind) == [.normal])
    }

    @Test("A step back on a straight line gives no hint")
    func stepBackOnAStraightLine() {
        #expect(turns([Spot(0, 0), Spot(0, 200), Spot(0.1, 198), Spot(0, 400)]).isEmpty)
    }

    @Test("Turning round at a stop stays a U-turn", arguments: [80.0, 65])
    func turningRoundAtAStop(metres: Double) {
        // A way to a stop and back, longer than a stub, with points every few metres.
        let corners = [Spot(0, 0), Spot(0, 200), Spot(metres, 200), Spot(0, 200.5), Spot(0, 0.5)]
        let found = turns(MadeUpRoute.along(corners, every: 3))
        #expect(found.map(\.kind).contains(.uTurn))
    }

    @Test("A turn-round over a few metres keeps its side")
    func narrowTurnRound() {
        // 95 degrees to the right twice, 3 m apart: a real U-turn to the right.
        let found = turns([95, 95], apart: [3])
        #expect(found.map(\.kind) == [.uTurn])
        #expect(found.map(\.direction) == [.right])
    }

    @Test("No hint in the first and the last 30 m")
    func ends() {
        func line(first: Double, last: Double) -> [Spot] { MadeUpRoute.legs([(first, 90)], last: last) }
        #expect(turns(line(first: 20, last: 200)).isEmpty)
        #expect(turns(line(first: 200, last: 20)).isEmpty)
        #expect(turns(line(first: 40, last: 40)).count == 1)
    }

    @Test("Points far apart give the hint at the corner")
    func sparsePoints() {
        let found = turns([Spot(0, 0), Spot(0, 400), Spot(400, 400), Spot(400, 800)])
        #expect(found.map(\.direction) == [.right, .left])
        #expect(found.map { Int($0.distance.rounded() / 10) } == [40, 80])
    }

    @Test("The turns still ahead, the next one first")
    func upcoming() {
        let hints = TurnInstructions(points: MadeUpRoute.points(MadeUpRoute.legs([(200, 90), (300, -90), (100, 90)],
                                                                                  last: 200)))
        let all = hints.turns
        #expect(all.count == 3)
        #expect(Array(hints.upcoming(from: 0)) == all)
        #expect(Array(hints.upcoming(from: all[0].distance)) == all, "the one right here is still ahead")
        #expect(Array(hints.upcoming(from: all[0].distance + 1)) == Array(all.dropFirst()))
        #expect(hints.upcoming(from: 5000).isEmpty)
    }

    @Test("Along a ride, the next hint comes closer and gives way to the one behind it")
    func withProgress() {
        let line = [Spot(0, 0), Spot(0, 300), Spot(300, 300), Spot(300, 600)]
        let hints = TurnInstructions(points: MadeUpRoute.points(line))
        var progress = RouteProgress(corners: line)
        var next: [Turn.Direction] = []
        var left = Double.infinity
        for state in progress.ride(MadeUpRoute.along(line)) {
            let along = state.distanceAlong ?? 0
            guard let turn = hints.upcoming(from: along).first else { continue }
            if next.last != turn.direction {
                next.append(turn.direction)
            } else {
                #expect(turn.distance - along <= left)
            }
            left = turn.distance - along
        }
        #expect(next == [.right, .left])
    }
}
