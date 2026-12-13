import Foundation

/// A place where the search may end, with what it costs to end there.
public struct Goal: Sendable {
    public var node: Int
    public var penalty: Double

    public init(node: Int, penalty: Double = 0) {
        self.node = node
        self.penalty = penalty
    }
}

public struct SearchResult: Sendable {
    public var path: [Int]
    /// Cost of the way plus the penalty of the goal it ends at.
    public var cost: Double
    public var length: Double
    public var goal: Int
    public var expanded: Int
}

extension Graph {
    /// The cheapest way from `start` to any of the goals. With `heuristic` off this is Dijkstra.
    public func search(from start: Int, to goals: [Goal], heuristic: Bool = true) -> SearchResult? {
        guard !goals.isEmpty else { return nil }
        var penalties: [Int: Double] = [:]
        for goal in goals { penalties[goal.node] = min(goal.penalty, penalties[goal.node] ?? .infinity) }
        let targets = penalties.map { (nodes[$0.key], $0.value) }
        // Lower bound of what is left: the closest goal as the crow flies, with its penalty.
        func estimate(_ node: Int) -> Double {
            guard heuristic else { return 0 }
            var best = Double.infinity
            for (place, penalty) in targets {
                best = min(best, nodes[node].distance(to: place) + penalty)
            }
            return best
        }

        // The virtual node −1 stands for “arrived”: reaching it from a goal costs the penalty.
        var cost: [Int: Double] = [start: 0]
        var parent: [Int: Int] = [:]
        var done = Set<Int>()
        var queue = Heap()
        queue.push(start, estimate(start))
        var end: (node: Int, cost: Double)?

        while let node = queue.pop() {
            if node == -1 { break }
            guard done.insert(node).inserted else { continue }
            let here = cost[node]!
            if let penalty = penalties[node], here + penalty < (end?.cost ?? .infinity) {
                end = (node, here + penalty)
                queue.push(-1, here + penalty)
            }
            for edge in edges[node] {
                let next = Int(edge.to)
                let total = here + Double(edge.cost)
                if total < cost[next] ?? .infinity, !done.contains(next) {
                    cost[next] = total
                    parent[next] = node
                    queue.push(next, total + estimate(next))
                }
            }
        }

        guard let end else { return nil }
        var path = [end.node]
        while let previous = parent[path[path.count - 1]] { path.append(previous) }
        path.reverse()
        let length = zip(path, path.dropFirst()).reduce(0) { $0 + nodes[$1.0].distance(to: nodes[$1.1]) }
        return SearchResult(path: path, cost: end.cost, length: length, goal: end.node, expanded: done.count)
    }
}

/// A binary min-heap of nodes by priority.
struct Heap {
    private var items: [(node: Int, priority: Double)] = []

    mutating func push(_ node: Int, _ priority: Double) {
        items.append((node, priority))
        var child = items.count - 1
        while child > 0 {
            let parent = (child - 1) / 2
            guard items[child].priority < items[parent].priority else { break }
            items.swapAt(child, parent)
            child = parent
        }
    }

    mutating func pop() -> Int? {
        guard !items.isEmpty else { return nil }
        items.swapAt(0, items.count - 1)
        let top = items.removeLast()
        var parent = 0
        while true {
            var smallest = parent
            for child in [2 * parent + 1, 2 * parent + 2] where child < items.count {
                if items[child].priority < items[smallest].priority { smallest = child }
            }
            if smallest == parent { break }
            items.swapAt(parent, smallest)
            parent = smallest
        }
        return top.node
    }
}
