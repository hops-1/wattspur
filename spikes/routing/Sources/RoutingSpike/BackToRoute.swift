import Foundation

/// The way back to a planned route: any place of it still ahead is a goal, and every metre of the
/// route that is left out costs `skipWeight`, so the tour is not cut short for a small gain.
public enum BackToRoute {
    /// - Parameters:
    ///   - route: nodes of the planned route in riding order.
    ///   - left: index in `route` where the rider left it.
    public static func goals(graph: Graph, route: [Int], left: Int, skipWeight: Double) -> [Goal] {
        var goals: [Goal] = []
        var skipped = 0.0
        for index in left..<route.count {
            if index > left {
                skipped += graph.nodes[route[index - 1]].distance(to: graph.nodes[route[index]])
            }
            goals.append(Goal(node: route[index], penalty: skipped * skipWeight))
        }
        return goals
    }
}
