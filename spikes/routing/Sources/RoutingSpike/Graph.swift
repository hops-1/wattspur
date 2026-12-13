import Foundation

public struct Coordinate: Sendable, Equatable {
    public var lat: Double
    public var lon: Double

    public init(_ lat: Double, _ lon: Double) {
        self.lat = lat
        self.lon = lon
    }

    /// Metres on a flat earth around the two points; good enough for a few kilometres.
    public func distance(to other: Coordinate) -> Double {
        let metresPerDegree = 111_195.0
        let x = (other.lon - lon) * cos((lat + other.lat) * .pi / 360)
        let y = other.lat - lat
        return (x * x + y * y).squareRoot() * metresPerDegree
    }
}

/// A road network. Every edge has a cost of at least its length, so the straight-line distance
/// never overestimates what is left and A* stays optimal.
public struct Graph: Sendable {
    public struct Edge: Sendable {
        public var to: Int32
        public var cost: Float
        public var length: Float
    }

    public private(set) var nodes: [Coordinate] = []
    public private(set) var edges: [[Edge]] = []

    public init() {}

    public var edgeCount: Int { edges.reduce(0) { $0 + $1.count } }

    @discardableResult
    public mutating func add(_ node: Coordinate) -> Int {
        nodes.append(node)
        edges.append([])
        return nodes.count - 1
    }

    /// `factor` is how unpleasant a metre of this way is; values below 1 are raised to 1.
    public mutating func connect(_ a: Int, _ b: Int, factor: Double = 1, oneWay: Bool = false) {
        // Slightly above the length, so that rounding to Float never drops below the heuristic.
        let length = nodes[a].distance(to: nodes[b])
        let cost = Float(length * max(1, factor) * 1.000001)
        edges[a].append(Edge(to: Int32(b), cost: cost, length: Float(length)))
        if !oneWay { edges[b].append(Edge(to: Int32(a), cost: cost, length: Float(length))) }
    }

    public func nearestNode(to point: Coordinate) -> Int? {
        nodes.indices.filter { !edges[$0].isEmpty }
            .min { nodes[$0].distance(to: point) < nodes[$1].distance(to: point) }
    }
}
