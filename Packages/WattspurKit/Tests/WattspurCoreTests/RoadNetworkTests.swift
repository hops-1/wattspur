import Foundation
import Testing
@testable import WattspurCore

/// The network of ways from vector tiles (B-414), with invented tiles.
struct RoadNetworkTests {
    private let x = 8600, y = 5400
    private let street = ["class": "minor"]

    private func graph(_ ways: [MadeUpTile.Way]) -> RoadGraph {
        RoadNetwork.graph(RoadTile.lines(MadeUpTile.data(ways), x: x, y: y))
    }

    private func node(_ graph: RoadGraph, _ place: (Int, Int), tile: Int = 0) -> Int? {
        let point = RoadTile.coordinate(SIMD2(Double((x + tile) * 4096 + place.0), Double(y * 4096 + place.1)))
        return graph.nodes.indices.first {
            GPXGeo.distance(graph.nodes[$0].latitude, graph.nodes[$0].longitude, point.latitude, point.longitude) < 0.5
        }
    }

    /// Whether one can ride from one place to the other.
    private func rides(_ graph: RoadGraph, _ from: (Int, Int), _ to: (Int, Int), tile: Int = 0) -> Bool {
        guard let start = node(graph, from), let goal = node(graph, to, tile: tile) else { return false }
        var waiting = [start], seen: Set<Int> = [start]
        while let here = waiting.popLast() {
            for edge in graph.edges[here] where seen.insert(Int(edge.to)).inserted { waiting.append(Int(edge.to)) }
        }
        return seen.contains(goal)
    }

    @Test func aLineEndingOnAnotherIsJoined() {
        let graph = graph([.init(street, [(100, 500), (900, 500)]), .init(street, [(500, 501), (500, 900)])])
        #expect(rides(graph, (100, 500), (500, 900)))
        #expect(rides(graph, (500, 900), (900, 500)))
    }

    @Test func aLineEndingAWayOffIsNotJoined() {
        let graph = graph([.init(street, [(100, 500), (900, 500)]), .init(street, [(500, 520), (500, 900)])])
        #expect(!rides(graph, (100, 500), (500, 900)))
    }

    @Test func crossingWaysOnTheGroundAreJoined() {
        let graph = graph([.init(street, [(100, 500), (900, 500)]), .init(street, [(500, 100), (500, 900)])])
        #expect(rides(graph, (100, 500), (500, 900)))
    }

    @Test(arguments: [["class": "minor", "brunnel": "bridge", "layer": "1"],
                      ["class": "minor", "brunnel": "tunnel", "layer": "-1"],
                      ["class": "minor", "brunnel": "bridge"]])
    func aBridgeOrTunnelJoinsNothingItCrosses(_ tags: [String: String]) {
        let graph = graph([.init(street, [(100, 500), (900, 500)]), .init(tags, [(500, 100), (500, 900)])])
        #expect(!rides(graph, (100, 500), (500, 900)))
    }

    @Test func aBridgeIsReachedAtItsEnds() {
        let bridge = ["class": "minor", "brunnel": "bridge", "layer": "1"]
        let graph = graph([.init(street, [(100, 100), (300, 100)]), .init(bridge, [(300, 100), (600, 100)])])
        #expect(rides(graph, (100, 100), (600, 100)))
    }

    @Test(arguments: [("1", true, false), ("-1", false, true), ("0", true, true)])
    func aOneWayStreetKeepsItsDirection(_ oneway: String, _ forth: Bool, _ back: Bool) {
        let graph = graph([.init(["class": "minor", "oneway": oneway], [(100, 500), (900, 500)])])
        #expect(rides(graph, (100, 500), (900, 500)) == forth)
        #expect(rides(graph, (900, 500), (100, 500)) == back)
    }

    @Test func aWayGoesOnInTheNextTile() {
        // Both tiles draw the way a little past their common edge.
        let west = RoadTile.lines(MadeUpTile.data([.init(street, [(3000, 500), (4160, 500)])]), x: x, y: y)
        let east = RoadTile.lines(MadeUpTile.data([.init(street, [(-64, 500), (900, 500)])]), x: x + 1, y: y)
        let graph = RoadNetwork.graph(west + east)
        #expect(rides(graph, (3000, 500), (900, 500), tile: 1))
        // Three places: both ends and the one on the edge, nothing of the margins.
        #expect(graph.nodes.count == 3)
    }

    @Test func stretchesCostTheirLengthTimesTheFactor() throws {
        let graph = graph([.init(["class": "primary"], [(0, 0), (4096, 0)])])
        let edge = try #require(graph.edges.first?.first)
        #expect(edge.length > 1000 && edge.length < 2500)
        #expect(abs(edge.cost - edge.length * 2.5) < 0.01)
    }

    @Test(arguments: [["class": "motorway"], ["class": "trunk"], ["class": "minor_construction"],
                      ["class": "path", "subclass": "steps"], ["class": "path", "subclass": "footway"],
                      ["class": "minor", "bicycle": "no"], ["class": "minor", "access": "no"],
                      ["class": "rail", "subclass": "rail"]])
    func waysNotForBicyclesAreLeftOut(_ tags: [String: String]) {
        #expect(RoadTile.bicycle(tags) == nil)
    }

    @Test func aFootwayOpenToBicyclesCounts() {
        #expect(RoadTile.bicycle(["class": "path", "subclass": "footway", "bicycle": "yes"]) != nil)
        #expect(RoadTile.bicycle(["class": "path", "subclass": "cycleway"])?.factor == 1)
    }

    @Test func onlyTheRoadLayerIsRead() {
        let data = MadeUpTile.data([.init(street, [(0, 0), (100, 0)])], layer: "waterway")
        #expect(RoadTile.lines(data, x: x, y: y).isEmpty)
    }

    /// The tiles come from the network: cut off or made-up bytes give fewer ways, never a crash.
    @Test func damagedBytesDoNotCrash() {
        let good = MadeUpTile.data([.init(street, [(100, 500), (900, 500), (900, 900)])])
        for length in 0..<good.count { _ = RoadTile.lines(good.prefix(length), x: x, y: y) }
        for index in good.indices {
            var bad = good
            bad[index] = 0xFF
            _ = RoadNetwork.graph(RoadTile.lines(bad, x: x, y: y))
        }
        #expect(RoadTile.lines(Data([0x1A, 0xFF, 0xFF, 0xFF, 0xFF, 0x0F]), x: x, y: y).isEmpty)
    }
}
