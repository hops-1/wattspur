import Foundation

/// Joins the ways of vector tiles into a network (B-414). Tiles are drawn for maps, not for
/// routing: lines are simplified, merged and cut at the tile edges, so where ways meet has to be
/// found again from the geometry: where two lines share a place, where one ends on another of the
/// same level, and where two of the same level cross, neither on a bridge nor in a tunnel.
/// How well that works: `docs/SPIKE-ROUTING.md`.
public enum RoadNetwork {
    /// How close counts as touching, in units of the tile: about 1 m in Central Europe.
    static let tolerance = 3.0

    public static func graph(_ lines: [RoadLine]) -> RoadGraph {
        let cuts = cuts(lines)
        var graph = RoadGraph()
        var places: [Cell: [(point: SIMD2<Double>, node: Int, layer: Int, isEnd: Bool)]] = [:]

        // One node per place; ways of different levels meet only where one of them ends.
        func node(_ point: SIMD2<Double>, layer: Int, isEnd: Bool) -> Int {
            let at = Cell(point, size: tolerance)
            for x in (at.x - 1)...(at.x + 1) {
                for y in (at.y - 1)...(at.y + 1) {
                    for entry in places[Cell(x: x, y: y)] ?? []
                    where distance(entry.point, point) <= tolerance && (entry.layer == layer || isEnd || entry.isEnd) {
                        return entry.node
                    }
                }
            }
            let new = graph.add(RoadTile.coordinate(point))
            places[at, default: []].append((point, new, layer, isEnd))
            return new
        }

        for (number, line) in lines.enumerated() where line.points.count > 1 {
            var previous = node(line.points[0], layer: line.layer, isEnd: true)
            for index in 0..<(line.points.count - 1) {
                let stops = (cuts[Segment(line: number, index: index)] ?? []).sorted { $0.share < $1.share }
                    .map { ($0.point, false) } + [(line.points[index + 1], index == line.points.count - 2)]
                for (point, isEnd) in stops {
                    let next = node(point, layer: line.layer, isEnd: isEnd)
                    guard next != previous else { continue }
                    let (a, b) = line.direction < 0 ? (next, previous) : (previous, next)
                    graph.connect(a, b, factor: line.factor, oneWay: line.direction != 0)
                    previous = next
                }
            }
        }
        return graph
    }

    // MARK: - Where lines meet

    private struct Cell: Hashable {
        var x: Int
        var y: Int

        init(x: Int, y: Int) {
            self.x = x
            self.y = y
        }

        init(_ point: SIMD2<Double>, size: Double) {
            x = Int((point.x / size).rounded(.down))
            y = Int((point.y / size).rounded(.down))
        }
    }

    /// The stretch of a line from its point `index` to the next.
    private struct Segment: Hashable {
        var line: Int
        var index: Int
    }

    private typealias Cut = (share: Double, point: SIMD2<Double>)

    /// Where each segment has to be cut in two, so the lines get a place in common.
    private static func cuts(_ lines: [RoadLine]) -> [Segment: [Cut]] {
        let size = 128.0
        var grid: [Cell: [Segment]] = [:]
        for (number, line) in lines.enumerated() {
            for index in 0..<max(0, line.points.count - 1) {
                let a = line.points[index], b = line.points[index + 1]
                let low = Cell(SIMD2(min(a.x, b.x) - tolerance, min(a.y, b.y) - tolerance), size: size)
                let high = Cell(SIMD2(max(a.x, b.x) + tolerance, max(a.y, b.y) + tolerance), size: size)
                for x in low.x...high.x {
                    for y in low.y...high.y { grid[Cell(x: x, y: y), default: []].append(Segment(line: number, index: index)) }
                }
            }
        }

        var cuts: [Segment: [Cut]] = [:]
        // A line that ends on another one.
        for (number, line) in lines.enumerated() {
            for end in [line.points.first, line.points.last].compactMap({ $0 }) {
                for segment in grid[Cell(end, size: size)] ?? []
                where segment.line != number && lines[segment.line].layer == line.layer {
                    let a = lines[segment.line].points[segment.index]
                    let step = lines[segment.line].points[segment.index + 1] - a
                    let squared = step.x * step.x + step.y * step.y
                    guard squared > 0 else { continue }
                    let share = max(0, min(1, ((end.x - a.x) * step.x + (end.y - a.y) * step.y) / squared))
                    if distance(end, a + step * share) <= tolerance { cuts[segment, default: []].append((share, end)) }
                }
            }
        }

        // Two ways on the ground that cross.
        var seen = Set<[Segment]>()
        for segments in grid.values {
            for (position, first) in segments.enumerated() {
                for second in segments[(position + 1)...] where first.line != second.line {
                    let p = lines[first.line], q = lines[second.line]
                    guard p.layer == q.layer, !p.isStructure, !q.isStructure,
                          seen.insert([first, second]).inserted else { continue }
                    let a = p.points[first.index], r = p.points[first.index + 1] - a
                    let c = q.points[second.index], s = q.points[second.index + 1] - c
                    let denominator = r.x * s.y - r.y * s.x
                    guard abs(denominator) > 1e-9 else { continue }
                    let t = ((c.x - a.x) * s.y - (c.y - a.y) * s.x) / denominator
                    let u = ((c.x - a.x) * r.y - (c.y - a.y) * r.x) / denominator
                    guard t > 0, t < 1, u > 0, u < 1 else { continue }
                    let point = a + r * t
                    cuts[first, default: []].append((t, point))
                    cuts[second, default: []].append((u, point))
                }
            }
        }
        return cuts
    }

    private static func distance(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Double {
        let step = a - b
        return (step.x * step.x + step.y * step.y).squareRoot()
    }
}
