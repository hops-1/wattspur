// Routes on the network from vector tiles against the network from the full OpenStreetMap data.
import Foundation
import RoutingSpike

/// Points every few metres along a path, to see whether two paths run the same way.
private func samples(_ graph: Graph, _ path: [Int]) -> [Coordinate] {
    var result: [Coordinate] = []
    for (a, b) in zip(path, path.dropFirst()) {
        let from = graph.nodes[a], to = graph.nodes[b]
        let steps = max(1, Int(from.distance(to: to) / 8))
        for step in 0..<steps {
            let t = Double(step) / Double(steps)
            result.append(Coordinate(from.lat + (to.lat - from.lat) * t, from.lon + (to.lon - from.lon) * t))
        }
    }
    if let last = path.last { result.append(graph.nodes[last]) }
    return result
}

/// The share of `path` within 15 m of `other`.
private func overlap(_ path: [Coordinate], _ other: [Coordinate]) -> Double {
    let near = path.filter { point in other.contains { abs($0.lat - point.lat) < 0.0002 && $0.distance(to: point) < 15 } }
    return Double(near.count) / Double(max(1, path.count))
}

/// The nodes of the largest connected part, directions ignored.
private func largestPart(_ graph: Graph) -> [Int] {
    var parent = Array(graph.nodes.indices)
    func root(_ n: Int) -> Int {
        var n = n
        while parent[n] != n { parent[n] = parent[parent[n]]; n = parent[n] }
        return n
    }
    for (a, list) in graph.edges.enumerated() {
        for edge in list { parent[root(a)] = root(Int(edge.to)) }
    }
    let groups = Dictionary(grouping: graph.nodes.indices, by: root)
    return groups.values.max { $0.count < $1.count } ?? []
}

func compareTiles(osm: URL, folder: URL, cases: URL?) throws {
    let full = try Overpass.bicycleGraph(json: Data(contentsOf: osm))
    var lines: [Tiles.Line] = [], bytes = 0
    for file in try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    where file.pathExtension == "pbf" {
        let numbers = file.deletingPathExtension().lastPathComponent.split(separator: "-").compactMap { Int($0) }
        let data = try Data(contentsOf: file)
        bytes += data.count
        lines += Tiles.lines(tile: data, x: numbers[0], y: numbers[1])
    }
    print(String(format: "tiles %.1f MB, %d bicycle lines · full data %d nodes", Double(bytes) / 1e6, lines.count, full.nodes.count))

    // Pairs of places inside the area, from the full data: short ones as a way back needs them, and long ones.
    let inside = largestPart(full).filter {
        let c = full.nodes[$0]
        return c.lat > 51.50 && c.lat < 51.57 && c.lon > 9.875 && c.lon < 9.99
    }
    var random = Seeded()
    var pairs: [(from: Int, to: Int, long: Bool)] = []
    var references: [SearchResult] = []
    while pairs.count < 600 {
        let long = pairs.count >= 500
        let from = inside.randomElement(using: &random)!, to = inside.randomElement(using: &random)!
        let apart = full.nodes[from].distance(to: full.nodes[to])
        guard long ? (3000...8000).contains(apart) : (300...2500).contains(apart),
              let result = full.search(from: from, to: [Goal(node: to)]) else { continue }
        pairs.append((from, to, long))
        references.append(result)
    }
    let reference = references.map { samples(full, $0.path) }

    print("| Anschlüsse | Strecken | Paare | ±5 % | über 10 % länger | über 10 % kürzer | kein Weg | gleicher Verlauf (Median) |")
    print("|---|---|---|---|---|---|---|---|")
    for (junctions, name) in zip(Tiles.Junctions.allCases, ["nur gemeinsame Punkte", "dazu Linienenden", "dazu Kreuzungen"]) {
        let graph = Tiles.graph(lines: lines, junctions: junctions)
        let part = largestPart(graph)
        let snap = pairs.map { (graph.nearestNode(to: full.nodes[$0.from])!, graph.nearestNode(to: full.nodes[$0.to])!) }
        for long in [false, true] {
            var total = 0, same = 0, longer = 0, shorter = 0, none = 0, shares: [Double] = []
            for (i, pair) in pairs.enumerated() where pair.long == long {
                total += 1
                guard let result = graph.search(from: snap[i].0, to: [Goal(node: snap[i].1)]) else { none += 1; continue }
                let ratio = result.length / max(1, references[i].length)
                if abs(ratio - 1) <= 0.05 { same += 1 }
                if ratio > 1.1 { longer += 1 }
                if ratio < 0.9 { shorter += 1 }
                shares.append(overlap(samples(graph, result.path), reference[i]))
            }
            shares.sort()
            func percent(_ n: Int) -> String { String(format: "%.0f %%", Double(n) / Double(max(1, total)) * 100) }
            print("| \(name) | \(long ? "3–8 km" : "0,3–2,5 km") | \(total) | \(percent(same)) | \(percent(longer)) | \(percent(shorter)) | \(percent(none)) | \(String(format: "%.0f %%", (shares.isEmpty ? 0 : shares[shares.count / 2]) * 100)) |")
        }
        print(String(format: "%@: %d nodes, %d edges, largest part %.0f %%, compact %.1f MB", name, graph.nodes.count, graph.edgeCount,
                     Double(part.count) / Double(graph.nodes.count) * 100,
                     Double(graph.nodes.count * MemoryLayout<Coordinate>.stride + graph.edgeCount * MemoryLayout<Graph.Edge>.stride) / 1e6))
        if let cases {
            let lengths = try String(contentsOf: cases, encoding: .utf8).split(separator: "\n").map { row in
                let v = row.split(separator: ",").compactMap { Double($0) }
                let from = graph.nearestNode(to: Coordinate(v[2], v[1]))!, to = graph.nearestNode(to: Coordinate(v[4], v[3]))!
                let length = graph.search(from: from, to: [Goal(node: to)])?.length
                return "\(Int(v[0])): \(Int(v[5])) → \(length.map { String(Int($0.rounded())) } ?? "–")"
            }
            print("ten cases: " + lengths.joined(separator: " · "))
        }
    }
}

/// The same numbers on every run.
private struct Seeded: RandomNumberGenerator {
    var state: UInt64 = 4711
    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state ^ (state >> 29)
    }
}
