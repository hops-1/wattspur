import Foundation

/// A bicycle network from OpenMapTiles vector tiles (OpenFreeMap), layer `transportation`.
/// Tiles are drawn for maps, not for routing: lines are simplified, merged and cut at the tile
/// edges, so where ways meet has to be found again from the geometry.
public enum Tiles {
    public enum Junctions: CaseIterable, Sendable {
        /// Only points two lines share.
        case sharedPoints
        /// Also where a line ends on another line of the same level.
        case lineEnds
        /// Also where two ways of the same level cross, neither on a bridge nor in a tunnel.
        case crossings
    }

    public struct Line: Sendable {
        /// Global coordinates at zoom 14, `extent` units per tile.
        public var points: [SIMD2<Double>]
        public var factor: Double
        public var direction: Int
        public var layer: Int
        public var structure: Bool

        public init(points: [SIMD2<Double>], factor: Double = 1, direction: Int = 0, layer: Int = 0,
                    structure: Bool = false) {
            (self.points, self.factor, self.direction, self.layer, self.structure) =
                (points, factor, direction, layer, structure)
        }
    }

    static let extent = 4096.0
    static let zoom = 14.0

    public static func coordinate(_ point: SIMD2<Double>) -> Coordinate {
        let n = pow(2, zoom) * extent
        let lat = atan(sinh(.pi * (1 - 2 * point.y / n))) * 180 / .pi
        return Coordinate(lat, point.x / n * 360 - 180)
    }

    // MARK: - Network

    /// - Parameter tolerance: how close counts as touching, in tile units (about 0.37 m each here).
    public static func graph(lines: [Line], junctions: Junctions, tolerance: Double = 3) -> Graph {
        struct Cell: Hashable { var x: Int, y: Int }
        func cell(_ point: SIMD2<Double>, _ size: Double) -> Cell {
            Cell(x: Int((point.x / size).rounded(.down)), y: Int((point.y / size).rounded(.down)))
        }
        func distance(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Double {
            let d = a - b
            return (d.x * d.x + d.y * d.y).squareRoot()
        }

        // Where each segment has to be cut: share of its length and the point there.
        var cuts: [[[(t: Double, point: SIMD2<Double>)]]] = lines.map {
            Array(repeating: [], count: max(0, $0.points.count - 1))
        }
        if junctions != .sharedPoints {
            let size = 128.0
            var segments: [Cell: [(line: Int, index: Int)]] = [:]
            for (l, line) in lines.enumerated() {
                for i in 0..<max(0, line.points.count - 1) {
                    let a = line.points[i], b = line.points[i + 1]
                    let low = cell(SIMD2(min(a.x, b.x) - tolerance, min(a.y, b.y) - tolerance), size)
                    let high = cell(SIMD2(max(a.x, b.x) + tolerance, max(a.y, b.y) + tolerance), size)
                    for x in low.x...high.x {
                        for y in low.y...high.y { segments[Cell(x: x, y: y), default: []].append((l, i)) }
                    }
                }
            }
            // A line that ends on another one.
            for (l, line) in lines.enumerated() {
                for end in [line.points.first, line.points.last].compactMap({ $0 }) {
                    for (other, i) in segments[cell(end, size)] ?? [] where other != l && lines[other].layer == line.layer {
                        let a = lines[other].points[i], d = lines[other].points[i + 1] - a
                        let length = d.x * d.x + d.y * d.y
                        guard length > 0 else { continue }
                        let t = max(0, min(1, ((end.x - a.x) * d.x + (end.y - a.y) * d.y) / length))
                        if distance(end, a + d * t) <= tolerance { cuts[other][i].append((t, end)) }
                    }
                }
            }
            if junctions == .crossings {
                var seen = Set<[Int]>()
                for list in segments.values {
                    for (n, first) in list.enumerated() {
                        for second in list[(n + 1)...] where first.line != second.line {
                            let p = lines[first.line], q = lines[second.line]
                            guard p.layer == q.layer, !p.structure, !q.structure,
                                  seen.insert([first.line, first.index, second.line, second.index]).inserted else { continue }
                            let a = p.points[first.index], r = p.points[first.index + 1] - a
                            let c = q.points[second.index], s = q.points[second.index + 1] - c
                            let denominator = r.x * s.y - r.y * s.x
                            guard abs(denominator) > 1e-9 else { continue }
                            let t = ((c.x - a.x) * s.y - (c.y - a.y) * s.x) / denominator
                            let u = ((c.x - a.x) * r.y - (c.y - a.y) * r.x) / denominator
                            guard t > 0, t < 1, u > 0, u < 1 else { continue }
                            let point = a + r * t
                            cuts[first.line][first.index].append((t, point))
                            cuts[second.line][second.index].append((u, point))
                        }
                    }
                }
            }
        }

        var graph = Graph()
        var places: [Cell: [(point: SIMD2<Double>, node: Int, layer: Int, end: Bool)]] = [:]
        // One node per place; ways of different levels meet only where one of them ends.
        func node(_ point: SIMD2<Double>, layer: Int, end: Bool) -> Int {
            let at = cell(point, tolerance)
            for x in (at.x - 1)...(at.x + 1) {
                for y in (at.y - 1)...(at.y + 1) {
                    for entry in places[Cell(x: x, y: y)] ?? []
                    where distance(entry.point, point) <= tolerance && (entry.layer == layer || end || entry.end) {
                        return entry.node
                    }
                }
            }
            let new = graph.add(coordinate(point))
            places[at, default: []].append((point, new, layer, end))
            return new
        }
        for (l, line) in lines.enumerated() where line.points.count > 1 {
            var previous = node(line.points[0], layer: line.layer, end: true)
            for i in 0..<(line.points.count - 1) {
                let stops = cuts[l][i].sorted { $0.t < $1.t }.map { ($0.point, false) }
                    + [(line.points[i + 1], i == line.points.count - 2)]
                for (point, end) in stops {
                    let next = node(point, layer: line.layer, end: end)
                    guard next != previous else { continue }
                    let (a, b) = line.direction < 0 ? (next, previous) : (previous, next)
                    graph.connect(a, b, factor: line.factor, oneWay: line.direction != 0)
                    previous = next
                }
            }
        }
        return graph
    }

    // MARK: - Reading

    /// The same guess as `Overpass.bicycle`, with what the tiles keep of the tags.
    public static func bicycle(_ tags: [String: String]) -> (factor: Double, direction: Int)? {
        let bicycle = tags["bicycle"] ?? ""
        let allowed = ["yes", "designated", "permissive"].contains(bicycle)
        if ["no", "dismount", "use_sidepath"].contains(bicycle) { return nil }
        if tags["access"] == "no", !allowed { return nil }
        var factor: Double
        switch (tags["class"] ?? "", tags["subclass"] ?? "") {
        case ("path", "cycleway"): factor = 1
        case ("path", "path"): factor = 1.3
        case ("path", "footway"), ("path", "pedestrian"), ("path", "bridleway"):
            guard allowed else { return nil }
            factor = 1.5
        case ("minor", _), ("service", _): factor = 1.15
        case ("track", _): factor = 1.2
        case ("tertiary", _): factor = 1.3
        case ("secondary", _): factor = 1.8
        case ("primary", _): factor = 2.5
        default: return nil
        }
        if bicycle == "designated" { factor = min(factor, 1.1) }
        if tags["surface"] == "unpaved" { factor *= 1.3 }
        return (factor, Int(tags["oneway"] ?? "0") ?? 0)
    }

    /// The bicycle ways of one tile, cut to the tile's own square.
    public static func lines(tile data: Data, x: Int, y: Int) -> [Line] {
        var result: [Line] = []
        let origin = SIMD2(Double(x), Double(y)) * extent
        for (field, value) in fields(data) where field == 3 {
            guard case .bytes(let layer) = value else { continue }
            var name = "", keys: [String] = [], values: [String] = [], features: [Data] = []
            for (field, value) in fields(layer) {
                guard case .bytes(let bytes) = value else { continue }
                switch field {
                case 1: name = String(decoding: bytes, as: UTF8.self)
                case 2: features.append(bytes)
                case 3: keys.append(String(decoding: bytes, as: UTF8.self))
                case 4:
                    var text = ""
                    for (kind, inner) in fields(bytes) {
                        switch inner {
                        case .bytes(let b): text = String(decoding: b, as: UTF8.self)
                        case .number(let n):
                            if kind == 4 { text = String(Int64(bitPattern: n)) }
                            if kind == 5 { text = String(n) }
                            if kind == 6 { text = String(Int64(n >> 1) ^ -Int64(n & 1)) }
                        }
                    }
                    values.append(text)
                default: break
                }
            }
            guard name == "transportation" else { continue }
            for feature in features {
                var tags: [String: String] = [:], geometry: [UInt64] = [], type: UInt64 = 0
                for (field, value) in fields(feature) {
                    switch (field, value) {
                    case (2, .bytes(let b)):
                        let numbers = varints(b)
                        for i in stride(from: 0, to: numbers.count - 1, by: 2) {
                            tags[keys[Int(numbers[i])]] = values[Int(numbers[i + 1])]
                        }
                    case (3, .number(let n)): type = n
                    case (4, .bytes(let b)): geometry = varints(b)
                    default: break
                    }
                }
                guard type == 2, let rule = bicycle(tags) else { continue }
                for part in parts(geometry) {
                    for piece in clip(part) {
                        result.append(Line(points: piece.map { $0 + origin }, factor: rule.factor,
                                           direction: rule.direction, layer: Int(tags["layer"] ?? "0") ?? 0,
                                           structure: ["bridge", "tunnel"].contains(tags["brunnel"] ?? "")))
                    }
                }
            }
        }
        return result
    }

    /// The line strings of a feature's drawing commands.
    private static func parts(_ commands: [UInt64]) -> [[SIMD2<Double>]] {
        var result: [[SIMD2<Double>]] = [], position = SIMD2<Double>(0, 0), i = 0
        while i < commands.count {
            let id = commands[i] & 7, count = Int(commands[i] >> 3)
            i += 1
            for _ in 0..<count where i + 1 < commands.count {
                position.x += Double(Int64(commands[i] >> 1) ^ -Int64(commands[i] & 1))
                position.y += Double(Int64(commands[i + 1] >> 1) ^ -Int64(commands[i + 1] & 1))
                i += 2
                if id == 1 { result.append([position]) } else { result[result.count - 1].append(position) }
            }
        }
        return result
    }

    /// Cuts off the buffer around the tile, which the neighbouring tile holds as well.
    static func clip(_ line: [SIMD2<Double>]) -> [[SIMD2<Double>]] {
        var pieces: [[SIMD2<Double>]] = [], piece: [SIMD2<Double>] = []
        for (a, b) in zip(line, line.dropFirst()) {
            let d = b - a
            var low = 0.0, high = 1.0, outside = false
            for (p, q) in [(-d.x, a.x), (d.x, extent - a.x), (-d.y, a.y), (d.y, extent - a.y)] {
                if p == 0 { if q < 0 { outside = true } }
                else if p < 0 { low = max(low, q / p) }
                else { high = min(high, q / p) }
            }
            guard !outside, low <= high else {
                if piece.count > 1 { pieces.append(piece) }
                piece = []
                continue
            }
            let start = a + d * low, stop = a + d * high
            if piece.last != start {
                if piece.count > 1 { pieces.append(piece) }
                piece = [start]
            }
            piece.append(stop)
        }
        if piece.count > 1 { pieces.append(piece) }
        return pieces
    }

    private enum Value { case number(UInt64), bytes(Data) }

    private static func varint(_ data: Data, _ i: inout Data.Index) -> UInt64 {
        var result: UInt64 = 0, shift: UInt64 = 0
        while i < data.endIndex {
            let byte = data[i]
            i += 1
            result |= UInt64(byte & 127) << shift
            if byte < 128 { break }
            shift += 7
        }
        return result
    }

    private static func varints(_ data: Data) -> [UInt64] {
        var i = data.startIndex, result: [UInt64] = []
        while i < data.endIndex { result.append(varint(data, &i)) }
        return result
    }

    private static func fields(_ data: Data) -> [(Int, Value)] {
        var i = data.startIndex, result: [(Int, Value)] = []
        while i < data.endIndex {
            let key = varint(data, &i), field = Int(key >> 3)
            switch key & 7 {
            case 0: result.append((field, .number(varint(data, &i))))
            case 2:
                let length = Int(varint(data, &i))
                let end = i + length
                result.append((field, .bytes(data[i..<end])))
                i = end
            case 5: i += 4
            default: i += 8
            }
        }
        return result
    }
}
