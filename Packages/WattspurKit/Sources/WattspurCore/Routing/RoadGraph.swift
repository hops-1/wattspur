import Foundation

/// The ways around a planned tour as points and the stretches between them, for the way back to the
/// route (B-414). Built from vector tiles by `RoadNetwork`; lives in memory only.
public struct RoadGraph: Sendable {
    public struct Edge: Sendable, Equatable {
        /// Index of the point the stretch leads to.
        public var to: Int32
        /// Metres times how unpleasant the way is: never below `length`.
        public var cost: Float
        public var length: Float
    }

    public private(set) var nodes: [PlannedTour.Point] = []
    /// The stretches that may be ridden from each node, in the order of `nodes`.
    public private(set) var edges: [[Edge]] = []

    public init() {}

    public var edgeCount: Int { edges.reduce(0) { $0 + $1.count } }

    mutating func add(_ node: PlannedTour.Point) -> Int {
        nodes.append(node)
        edges.append([])
        return nodes.count - 1
    }

    /// `factor` below 1 counts as 1; a one-way stretch leads from `a` to `b` only.
    mutating func connect(_ a: Int, _ b: Int, factor: Double, oneWay: Bool) {
        let length = GPXGeo.distance(nodes[a].latitude, nodes[a].longitude, nodes[b].latitude, nodes[b].longitude)
        let cost = Float(length * max(1, factor))
        edges[a].append(Edge(to: Int32(b), cost: cost, length: Float(length)))
        if !oneWay { edges[b].append(Edge(to: Int32(a), cost: cost, length: Float(length))) }
    }
}
