import Foundation

/// The way back to a planned tour over the ways around it (B-415). Every place of the tour still
/// ahead is a goal, and each metre of the tour left out counts `skipWeight` metres, so the tour is
/// not cut short for a small gain. The search is Dijkstra's (`docs/SPIKE-ROUTING.md`): it looks at
/// all ways in the order of their cost and stops at the cheapest goal.
///
/// Building it matches the whole tour to the network, so the app does that off the main thread,
/// like the search itself.
public struct WayBack: Sendable {
    public struct Path: Sendable, Equatable {
        /// From the place next to the rider to the place on the tour.
        public var points: [PlannedTour.Point]
        public var metres: Double
        /// Metres along the tour where the path meets it.
        public var rejoinAlong: Double

        public init(points: [PlannedTour.Point], metres: Double, rejoinAlong: Double) {
            self.points = points
            self.metres = metres
            self.rejoinAlong = rejoinAlong
        }
    }

    /// What a metre of the tour left out costs, against a metre of street ridden.
    public static let skipWeight = 0.6
    /// Further from every way than this, in metres, there is no start.
    static let startReach = 50.0
    /// A way this close to the tour, running along it, carries the tour.
    static let goalReach = 12.0
    /// Metres of tour behind the place left that still count as ahead.
    static let backSlack = 30.0
    /// Past this cost the search gives up: such a way back helps nobody.
    static let longestCost = 15_000.0

    /// A place on a stretch: `share` of the way from its node to the next.
    private struct Spot: Hashable, Sendable {
        var node: Int
        var edge: Int
    }

    private struct Goal: Sendable {
        var share: Double
        var along: Double
    }

    private let graph: RoadGraph
    private let origin: PlannedTour.Point
    private let cosine: Double
    /// The stretches in the squares of a grid of `cellSize` metres.
    private var grid: [SIMD2<Int32>: [Spot]] = [:]
    private var goals: [Spot: [Goal]] = [:]

    private static let cellSize = 100.0

    public init(graph: RoadGraph, tour: [PlannedTour.Point]) {
        self.graph = graph
        origin = tour.first ?? PlannedTour.Point(latitude: 0, longitude: 0)
        cosine = cos(origin.latitude * .pi / 180)
        for (node, edges) in graph.edges.enumerated() {
            for (index, edge) in edges.enumerated() {
                let a = flat(graph.nodes[node]), b = flat(graph.nodes[Int(edge.to)])
                let reach = SIMD2(Self.startReach, Self.startReach)
                let low = Self.cell(SIMD2(min(a.x, b.x), min(a.y, b.y)) - reach)
                let high = Self.cell(SIMD2(max(a.x, b.x), max(a.y, b.y)) + reach)
                for x in low.x...high.x {
                    for y in low.y...high.y { grid[SIMD2(x, y), default: []].append(Spot(node: node, edge: index)) }
                }
            }
        }
        match(tour)
    }

    /// The cheapest way from `position` onto the tour, at or beyond `leftAt` metres along it; `nil`
    /// without a way near the position or without a way back.
    public func path(from position: PlannedTour.Point, leftAt: Double) -> Path? {
        let here = flat(position)
        let near = (grid[Self.cell(here)] ?? []).map { ($0, project(here, onto: $0)) }
        guard let closest = near.map(\.1.distance).min(), closest <= Self.startReach else { return nil }

        var cost: [Int: Double] = [:], parent: [Int: Int] = [:]
        /// The stretch a node was first reached on from the position, with the share of it.
        var start: [Int: (spot: Spot, share: Double)] = [:]
        var queue = CostQueue()
        var best: (cost: Double, node: Int?, spot: Spot, from: Double, goal: Goal)?

        func offer(_ goal: Goal, on spot: Spot, base: Double, from: Double, node: Int?) {
            guard goal.along >= leftAt - Self.backSlack else { return }
            let edge = graph.edges[spot.node][spot.edge]
            let total = base + (goal.share - from) * Double(edge.cost) + max(0, goal.along - leftAt) * Self.skipWeight
            if total < best?.cost ?? Self.longestCost { best = (total, node, spot, from, goal) }
        }

        // Both ways of a street the rider may be on, and whatever else is as close.
        for (spot, place) in near where place.distance <= closest + 1 {
            let edge = graph.edges[spot.node][spot.edge], to = Int(edge.to)
            let rest = (1 - place.share) * Double(edge.cost)
            if rest < cost[to] ?? .infinity {
                cost[to] = rest
                start[to] = (spot, place.share)
                queue.push(to, rest)
            }
            for goal in goals[spot] ?? [] where goal.share >= place.share {
                offer(goal, on: spot, base: 0, from: place.share, node: nil)
            }
        }

        var done = Set<Int>()
        while let (node, here) = queue.pop() {
            if here >= best?.cost ?? Self.longestCost { break }
            guard done.insert(node).inserted else { continue }
            for (index, edge) in graph.edges[node].enumerated() {
                let spot = Spot(node: node, edge: index)
                for goal in goals[spot] ?? [] { offer(goal, on: spot, base: here, from: 0, node: node) }
                let next = Int(edge.to), total = here + Double(edge.cost)
                if total < cost[next] ?? .infinity, !done.contains(next) {
                    cost[next] = total
                    parent[next] = node
                    start[next] = nil
                    queue.push(next, total)
                }
            }
        }

        guard let best else { return nil }
        // Back from the goal to the stretch the rider is on.
        var nodes: [Int] = [], node = best.node
        while let current = node {
            nodes.append(current)
            node = start[current] == nil ? parent[current] : nil
        }
        nodes.reverse()
        var points: [PlannedTour.Point] = []
        if let first = nodes.first, let origin = start[first] {
            points.append(place(on: origin.spot, at: origin.share))
        } else {
            points.append(place(on: best.spot, at: best.from))
        }
        points += nodes.map { graph.nodes[$0] }
        points.append(place(on: best.spot, at: best.goal.share))
        return Path(points: points, metres: Self.length(points), rejoinAlong: best.goal.along)
    }

    static func length(_ points: [PlannedTour.Point]) -> Double {
        zip(points, points.dropFirst()).reduce(0) {
            $0 + GPXGeo.distance($1.0.latitude, $1.0.longitude, $1.1.latitude, $1.1.longitude)
        }
    }

    /// Finds the stretches the tour runs on: every few metres of the tour, the ways close by that
    /// run the same direction, so a way that only crosses it, say on a bridge, is no goal.
    private mutating func match(_ tour: [PlannedTour.Point]) {
        var along = 0.0
        for (a, b) in zip(tour, tour.dropFirst()) {
            let from = flat(a), step = flat(b) - from
            let length = (step.x * step.x + step.y * step.y).squareRoot()
            guard length > 0 else { continue }
            let count = max(1, Int((length / 8).rounded(.up)))
            for index in 0...count {
                let part = Double(index) / Double(count)
                let sample = from + step * part
                for spot in grid[Self.cell(sample)] ?? [] {
                    let edge = graph.edges[spot.node][spot.edge]
                    let way = flat(graph.nodes[Int(edge.to)]) - flat(graph.nodes[spot.node])
                    let wayLength = (way.x * way.x + way.y * way.y).squareRoot()
                    // Within 45 degrees, either way round.
                    guard wayLength > 0, abs(way.x * step.x + way.y * step.y) >= 0.7 * wayLength * length else { continue }
                    let place = project(sample, onto: spot)
                    guard place.distance <= Self.goalReach else { continue }
                    goals[spot, default: []].append(Goal(share: place.share, along: along + length * part))
                }
            }
            along += length
        }
    }

    // MARK: - Flat coordinates

    /// Metres east and north of the start of the tour.
    private func flat(_ point: PlannedTour.Point) -> SIMD2<Double> {
        SIMD2((point.longitude - origin.longitude) * 111_195 * cosine, (point.latitude - origin.latitude) * 111_195)
    }

    private static func cell(_ point: SIMD2<Double>) -> SIMD2<Int32> {
        SIMD2(Int32(clamping: Int((point.x / cellSize).rounded(.down))),
              Int32(clamping: Int((point.y / cellSize).rounded(.down))))
    }

    private func project(_ point: SIMD2<Double>, onto spot: Spot) -> (share: Double, distance: Double) {
        let a = flat(graph.nodes[spot.node])
        let step = flat(graph.nodes[Int(graph.edges[spot.node][spot.edge].to)]) - a
        let squared = step.x * step.x + step.y * step.y
        let offset = point - a
        let share = squared > 0 ? min(max((offset.x * step.x + offset.y * step.y) / squared, 0), 1) : 0
        let rest = offset - step * share
        return (share, (rest.x * rest.x + rest.y * rest.y).squareRoot())
    }

    private func place(on spot: Spot, at share: Double) -> PlannedTour.Point {
        let a = graph.nodes[spot.node], b = graph.nodes[Int(graph.edges[spot.node][spot.edge].to)]
        return PlannedTour.Point(latitude: a.latitude + (b.latitude - a.latitude) * share,
                                 longitude: a.longitude + (b.longitude - a.longitude) * share)
    }
}

/// A binary min-heap of nodes by their cost.
private struct CostQueue {
    private var items: [(node: Int, cost: Double)] = []

    mutating func push(_ node: Int, _ cost: Double) {
        items.append((node, cost))
        var child = items.count - 1
        while child > 0 {
            let parent = (child - 1) / 2
            guard items[child].cost < items[parent].cost else { break }
            items.swapAt(child, parent)
            child = parent
        }
    }

    mutating func pop() -> (Int, Double)? {
        guard !items.isEmpty else { return nil }
        items.swapAt(0, items.count - 1)
        let top = items.removeLast()
        var parent = 0
        while true {
            var smallest = parent
            for child in [2 * parent + 1, 2 * parent + 2] where child < items.count && items[child].cost < items[smallest].cost {
                smallest = child
            }
            if smallest == parent { break }
            items.swapAt(parent, smallest)
            parent = smallest
        }
        return (top.node, top.cost)
    }
}
