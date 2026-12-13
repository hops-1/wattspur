import Testing
@testable import RoutingSpike

struct SearchTests {
    /// A square of `side` × `side` places about 100 m apart, with random cost factors and gaps.
    private func grid(side: Int, seed: Int) -> Graph {
        var graph = Graph()
        for row in 0..<side {
            for column in 0..<side { graph.add(Coordinate(50 + Double(row) * 0.0009, 8 + Double(column) * 0.0014)) }
        }
        var state = seed
        func next() -> Int {
            state = (state * 1_103_515_245 + 12_345) % 2_147_483_648
            return state >> 16
        }
        for node in 0..<(side * side) {
            for other in [node + 1, node + side] where other < side * side && (other != node + 1 || other % side != 0) {
                if next() % 6 == 0 { continue }
                graph.connect(node, other, factor: 1 + Double(next() % 30) / 10, oneWay: next() % 8 == 0)
            }
        }
        return graph
    }

    @Test func aStarCostsTheSameAsDijkstra() {
        var found = 0
        for seed in 1...40 {
            let graph = grid(side: 12, seed: seed)
            let goals = [Goal(node: 143, penalty: 0), Goal(node: 77, penalty: 400), Goal(node: 11, penalty: 900)]
            let fast = graph.search(from: 0, to: goals)
            let slow = graph.search(from: 0, to: goals, heuristic: false)
            #expect((fast == nil) == (slow == nil))
            if let fast, let slow {
                found += 1
                #expect(abs(fast.cost - slow.cost) < 0.001)
                #expect(fast.expanded <= slow.expanded)
            }
        }
        #expect(found > 20)
    }

    @Test func aOneWayStreetIsNotRiddenBackwards() {
        var graph = Graph()
        let a = graph.add(Coordinate(50, 8)), b = graph.add(Coordinate(50, 8.001))
        let c = graph.add(Coordinate(50.001, 8.0005))
        graph.connect(b, a, oneWay: true)
        graph.connect(a, c)
        graph.connect(c, b)
        #expect(graph.search(from: a, to: [Goal(node: b)])?.path == [a, c, b])
        #expect(graph.search(from: b, to: [Goal(node: a)])?.path == [b, a])
    }

    @Test func noWayGivesNoResult() {
        var graph = Graph()
        let a = graph.add(Coordinate(50, 8)), b = graph.add(Coordinate(50, 8.001))
        graph.connect(b, a, oneWay: true)
        #expect(graph.search(from: a, to: [Goal(node: b)]) == nil)
        #expect(graph.search(from: a, to: []) == nil)
    }

    @Test func skippingThePlannedRouteCosts() {
        var graph = Graph()
        for step in 0..<5 { graph.add(Coordinate(50, 8 + Double(step) * 0.002)) }
        for step in 0..<4 { graph.connect(step, step + 1) }
        // Off the route below its first place, with a shorter way to a place far ahead.
        let off = graph.add(Coordinate(49.997, 8.005))
        graph.connect(off, 0)
        graph.connect(off, 3)
        let route = [0, 1, 2, 3, 4]
        let strict = BackToRoute.goals(graph: graph, route: route, left: 0, skipWeight: 1)
        let loose = BackToRoute.goals(graph: graph, route: route, left: 0, skipWeight: 0)
        #expect(graph.search(from: off, to: strict)?.goal == 0)
        #expect(graph.search(from: off, to: loose)?.goal == 3)
    }

    @Test func bicycleRules() {
        #expect(Overpass.bicycle(["highway": "motorway"]) == nil)
        #expect(Overpass.bicycle(["highway": "footway"]) == nil)
        #expect(Overpass.bicycle(["highway": "residential", "oneway": "yes"])?.direction == 1)
        #expect(Overpass.bicycle(["highway": "residential", "oneway": "yes", "oneway:bicycle": "no"])?.direction == 0)
    }
}
