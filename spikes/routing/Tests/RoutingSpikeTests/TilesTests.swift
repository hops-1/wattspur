import Testing
@testable import RoutingSpike

struct TilesTests {
    private func line(_ points: [(Double, Double)], layer: Int = 0, structure: Bool = false) -> Tiles.Line {
        Tiles.Line(points: points.map { SIMD2(35_000_000 + $0.0, 22_000_000 + $0.1) }, layer: layer, structure: structure)
    }

    private func connected(_ graph: Graph, _ a: (Double, Double), _ b: (Double, Double)) -> Bool {
        let from = graph.nearestNode(to: Tiles.coordinate(SIMD2(35_000_000 + a.0, 22_000_000 + a.1)))!
        let to = graph.nearestNode(to: Tiles.coordinate(SIMD2(35_000_000 + b.0, 22_000_000 + b.1)))!
        return graph.search(from: from, to: [Goal(node: to)]) != nil
    }

    @Test func aLineEndingOnAnotherIsJoined() {
        let lines = [line([(0, 0), (200, 0)]), line([(100, 1), (100, 100)])]
        #expect(!connected(Tiles.graph(lines: lines, junctions: .sharedPoints), (0, 0), (100, 100)))
        #expect(connected(Tiles.graph(lines: lines, junctions: .lineEnds), (0, 0), (100, 100)))
    }

    @Test func crossingsAreJoinedExceptAcrossABridge() {
        let flat = [line([(0, 0), (200, 0)]), line([(100, -100), (100, 100)])]
        #expect(!connected(Tiles.graph(lines: flat, junctions: .lineEnds), (0, 0), (100, 100)))
        #expect(connected(Tiles.graph(lines: flat, junctions: .crossings), (0, 0), (100, 100)))
        let bridge = [flat[0], line([(100, -100), (100, 100)], layer: 1, structure: true)]
        #expect(!connected(Tiles.graph(lines: bridge, junctions: .crossings), (0, 0), (100, 100)))
    }

    @Test func theBufferAroundATileIsCutOff() {
        let pieces = Tiles.clip([SIMD2(-50, 10), SIMD2(100, 10), SIMD2(4200, 10)])
        #expect(pieces == [[SIMD2(0, 10), SIMD2(100, 10), SIMD2(4096, 10)]])
    }
}
