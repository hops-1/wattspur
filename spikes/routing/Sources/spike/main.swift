// spike <overpass.json> <output folder> [skip weight]
// Invents a route in the data, leaves it ten times and measures the way back.
import Foundation
import RoutingSpike

let arguments = CommandLine.arguments
if arguments.count >= 4, arguments[1] == "tiles" {   // spike tiles <overpass.json> <tile folder> [cases.csv]
    try compareTiles(osm: URL(filePath: arguments[2]), folder: URL(filePath: arguments[3]),
                     cases: arguments.count > 4 ? URL(filePath: arguments[4]) : nil)
    exit(0)
}
guard arguments.count >= 3 else { print("spike <overpass.json> <out> [skipWeight]"); exit(64) }
let skipWeight = arguments.count > 3 ? Double(arguments[3]) ?? 0.6 : 0.6
let output = URL(filePath: arguments[2])

func measure<T>(_ work: () throws -> T) rethrows -> (T, Double) {
    let clock = ContinuousClock()
    let start = clock.now
    let value = try work()
    let duration = start.duration(to: clock.now).components
    return (value, Double(duration.seconds) * 1000 + Double(duration.attoseconds) / 1e15)
}

/// The same numbers on every run.
struct Random: RandomNumberGenerator {
    var state: UInt64 = 29
    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state ^ (state >> 29)
    }
}

let data = try Data(contentsOf: URL(filePath: arguments[1]))
let (graph, buildTime) = try measure { try Overpass.bicycleGraph(json: data) }
print(String(format: "data %.1f MB · graph %d nodes, %d edges · built in %.0f ms",
             Double(data.count) / 1e6, graph.nodes.count, graph.edgeCount, buildTime))

// The route: through four places spread over the area.
let lats = graph.nodes.map(\.lat), lons = graph.nodes.map(\.lon)
let (south, north, west, east) = (lats.min()!, lats.max()!, lons.min()!, lons.max()!)
func place(_ x: Double, _ y: Double) -> Int {
    graph.nearestNode(to: Coordinate(south + (north - south) * y, west + (east - west) * x))!
}
var route: [Int] = []
let stops = [place(0.25, 0.25), place(0.3, 0.7), place(0.7, 0.75), place(0.75, 0.3)]
for (a, b) in zip(stops, stops.dropFirst()) {
    guard let leg = graph.search(from: a, to: [Goal(node: b)]) else { fatalError("no route between stops") }
    route += route.isEmpty ? leg.path : Array(leg.path.dropFirst())
}
let onRoute = Set(route)
let routeLength = zip(route, route.dropFirst()).reduce(0) { $0 + graph.nodes[$1.0].distance(to: graph.nodes[$1.1]) }
print(String(format: "route %.1f km, %d nodes, skip weight %.1f", routeLength / 1000, route.count, skipWeight))

var random = Random()
var cases: [(left: Int, position: Int, result: SearchResult)] = []
var rows = ["| Fall | abgekommen (Luftlinie) | Weg zurück | ausgelassen | A* | Dijkstra | besuchte Knoten A* / Dijkstra |",
            "|---|---|---|---|---|---|---|"]
var links: [String] = []
while cases.count < 10 {
    // Leave the route somewhere in the first 80 % and keep heading one way, without looking back.
    let left = Int.random(in: 0..<(route.count * 8 / 10), using: &random)
    let wanted = Double.random(in: 500...3000, using: &random)
    let heading = Double.random(in: 0..<(2 * .pi), using: &random)
    let start = graph.nodes[route[left]]
    let aim = Coordinate(start.lat + cos(heading) * 0.1, start.lon + sin(heading) * 0.16)
    var trail = [(node: route[left], ridden: 0.0)]
    var visited: Set<Int> = [route[left]]
    while let here = trail.last, here.ridden < wanted {
        let ahead = graph.edges[here.node].filter { !visited.contains(Int($0.to)) && !onRoute.contains(Int($0.to)) }
        guard let edge = ahead.min(by: { graph.nodes[Int($0.to)].distance(to: aim) < graph.nodes[Int($1.to)].distance(to: aim) })
        else { trail.removeLast(); continue }   // dead end: turn around
        visited.insert(Int(edge.to))
        trail.append((Int(edge.to), here.ridden + Double(edge.length)))
    }
    guard let node = trail.last?.node else { continue }
    let away = route.map { graph.nodes[$0].distance(to: graph.nodes[node]) }.min()!
    guard away > 100, !cases.contains(where: { $0.position == node }) else { continue }

    let goals = BackToRoute.goals(graph: graph, route: route, left: left, skipWeight: skipWeight)
    let (fast, fastTime) = measure { graph.search(from: node, to: goals) }
    let (slow, slowTime) = measure { graph.search(from: node, to: goals, heuristic: false) }
    guard let fast, let slow else { continue }   // a dead end of a one-way street
    precondition(abs(fast.cost - slow.cost) < 0.5, "A* \(fast.cost) differs from Dijkstra \(slow.cost)")
    let skipped = (goals.first { $0.node == fast.goal }?.penalty ?? 0) / max(skipWeight, 0.0001)
    cases.append((left, node, fast))
    rows.append(String(format: "| %d | %.0f m | %.0f m | %.0f m | %.1f ms | %.1f ms | %d / %d |",
                       cases.count, away, fast.length, skipped, fastTime, slowTime, fast.expanded, slow.expanded))
    let from = graph.nodes[node], to = graph.nodes[fast.goal]
    links.append(String(format: "%d,%.6f,%.6f,%.6f,%.6f,%.0f", cases.count, from.lon, from.lat, to.lon, to.lat, fast.length))
}
print(rows.joined(separator: "\n"))
try links.joined(separator: "\n").write(to: output.appending(path: "cases.csv"), atomically: true, encoding: .utf8)

// For comparison: routes across the whole area from one point to another.
print("| quer durch das Gebiet | Weg | A* | Dijkstra |\n|---|---|---|---|")
for (from, to) in [(place(0.05, 0.05), place(0.95, 0.95)), (place(0.05, 0.95), place(0.95, 0.05)), (place(0.05, 0.5), place(0.95, 0.5))] {
    let (fast, fastTime) = measure { graph.search(from: from, to: [Goal(node: to)]) }
    let (_, slowTime) = measure { graph.search(from: from, to: [Goal(node: to)], heuristic: false) }
    if let fast {
        print(String(format: "| A nach B | %.1f km | %.0f ms | %.0f ms |", fast.length / 1000, fastTime, slowTime))
    }
}
print(String(format: "compact graph about %.1f MB",
             Double(graph.nodes.count * MemoryLayout<Coordinate>.stride + graph.edgeCount * MemoryLayout<Graph.Edge>.stride) / 1e6))

// A map of the area with the route (magenta) and the ways back (blue).
let size = 1600.0
let scaleY = size / (north - south)
let scaleX = scaleY * cos(south * .pi / 180)
func point(_ node: Int) -> String {
    let c = graph.nodes[node]
    return String(format: "%.0f,%.0f", (c.lon - west) * scaleX, (north - c.lat) * scaleY)
}
var svg = [String(format: "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 %.0f %.0f' font-family='sans-serif'>",
                  (east - west) * scaleX, size),
           "<rect width='100%' height='100%' fill='white'/>"]
var ways = ""
for (a, list) in graph.edges.enumerated() {
    for edge in list where a < Int(edge.to) { ways += "M\(point(a))L\(point(Int(edge.to)))" }
}
svg.append("<path d='\(ways)' stroke='#d0d0d0' stroke-width='0.7' fill='none'/>")
svg.append("<polyline points='\(route.map(point).joined(separator: " "))' stroke='#C2187A' stroke-width='5' fill='none' opacity='0.7'/>")
for (number, item) in cases.enumerated() {
    svg.append("<polyline points='\(item.result.path.map(point).joined(separator: " "))' stroke='#1F5BD8' stroke-width='5' fill='none'/>")
    let xy = point(item.position).split(separator: ",")
    svg.append("<circle cx='\(xy[0])' cy='\(xy[1])' r='11' fill='#1F5BD8'/><text x='\(xy[0])' y='\(xy[1])' dy='5' text-anchor='middle' font-size='14' fill='white'>\(number + 1)</text>")
}
svg.append("<text x='10' y='\(Int(size) - 10)' font-size='18'>© OpenStreetMap-Mitwirkende</text></svg>")
try svg.joined(separator: "\n").write(to: output.appending(path: "map.svg"), atomically: true, encoding: .utf8)
