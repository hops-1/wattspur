import Foundation

/// A way out of a vector tile, as far as a bicycle may use it.
public struct RoadLine: Sendable, Equatable {
    /// Places on the whole world at zoom 14, `RoadTile.extent` units per tile.
    public var points: [SIMD2<Double>]
    /// How unpleasant a metre of the way is, at least 1.
    public var factor: Double
    /// 0 both ways, 1 only in the order of `points`, −1 only against it.
    public var direction: Int
    /// The level of the way, so that a bridge does not join what runs beneath it.
    public var layer: Int
    /// On a bridge or in a tunnel.
    public var isStructure: Bool

    public init(points: [SIMD2<Double>], factor: Double = 1, direction: Int = 0, layer: Int = 0,
                isStructure: Bool = false) {
        self.points = points
        self.factor = factor
        self.direction = direction
        self.layer = layer
        self.isStructure = isStructure
    }
}

/// Reads the layer `transportation` of a vector tile in the OpenMapTiles scheme at zoom 14, as
/// OpenFreeMap serves it (Mapbox Vector Tile, a protocol buffer). The bytes come from the network,
/// so whatever does not fit is left out instead of being trusted.
public enum RoadTile {
    public static let zoom = 14
    public static let extent = 4096.0

    /// The place on the earth of a place of `RoadLine.points`.
    public static func coordinate(_ point: SIMD2<Double>) -> PlannedTour.Point {
        let size = pow(2, Double(zoom)) * extent
        let latitude = atan(sinh(.pi * (1 - 2 * point.y / size))) * 180 / .pi
        return PlannedTour.Point(latitude: latitude, longitude: point.x / size * 360 - 180)
    }

    /// The ways a bicycle may use in the tile `x`/`y`, cut to the tile's own square.
    public static func lines(_ data: Data, x: Int, y: Int) -> [RoadLine] {
        var result: [RoadLine] = []
        eachWay(data, x: x, y: y) { tags, pieces in
            guard let rule = bicycle(tags) else { return }
            let level = Int(tags["layer"] ?? "") ?? 0
            let isStructure = ["bridge", "tunnel"].contains(tags["brunnel"] ?? "")
            for piece in pieces() {
                result.append(RoadLine(points: piece, factor: rule.factor, direction: rule.direction,
                                       layer: level, isStructure: isStructure))
            }
        }
        return result
    }

    /// Every way one might ride along in the tile, with what is known of its surface (B-420). Unlike
    /// `lines` without the bicycle's rules: the tour says where it goes, the way only what is there.
    public static func surfaceWays(_ data: Data, x: Int, y: Int) -> [SurfaceWay] {
        var result: [SurfaceWay] = []
        eachWay(data, x: x, y: y) { tags, pieces in
            let kind = tags["class"] ?? ""
            guard !["motorway", "rail", "transit", "ferry", "aerialway"].contains(kind),
                  !kind.hasSuffix("_construction") else { return }
            let surface: SurfaceWay.Surface? = switch tags["surface"] {
            case "paved": .paved
            case "unpaved": .unpaved
            default: nil
            }
            for piece in pieces() { result.append(SurfaceWay(points: piece, surface: surface)) }
        }
        return result
    }

    /// Each line of the layer `transportation`: its attributes and, asked for, its drawing in places
    /// of the whole world.
    private static func eachWay(_ data: Data, x: Int, y: Int,
                                _ body: (_ tags: [String: String], _ pieces: () -> [[SIMD2<Double>]]) -> Void) {
        let origin = SIMD2(Double(x), Double(y)) * extent
        for case (3, .bytes(let layer)) in fields(data) {
            var name = "", keys: [String] = [], values: [String] = [], features: [Data] = []
            for case (let field, .bytes(let bytes)) in fields(layer) {
                switch field {
                case 1: name = String(decoding: bytes, as: UTF8.self)
                case 2: features.append(bytes)
                case 3: keys.append(String(decoding: bytes, as: UTF8.self))
                case 4: values.append(text(bytes))
                default: break
                }
            }
            guard name == "transportation" else { continue }
            for feature in features {
                var tags: [String: String] = [:], geometry: [UInt64] = [], type: UInt64 = 0
                for (field, value) in fields(feature) {
                    switch (field, value) {
                    case (2, .bytes(let bytes)):
                        let numbers = varints(bytes)
                        for index in stride(from: 0, to: numbers.count - 1, by: 2)
                        where numbers[index] < keys.count && numbers[index + 1] < values.count {
                            tags[keys[Int(numbers[index])]] = values[Int(numbers[index + 1])]
                        }
                    case (3, .number(let number)): type = number
                    case (4, .bytes(let bytes)): geometry = varints(bytes)
                    default: break
                    }
                }
                // Type 2 is a line; areas such as a bridge's outline are no way.
                guard type == 2 else { continue }
                body(tags) { parts(geometry).flatMap(clip).map { $0.map { $0 + origin } } }
            }
        }
    }

    /// Only the road layer of a tile, as a tile of its own: what is kept on the device, about a ninth
    /// of the whole. `nil` where the tile has no roads.
    public static func roads(of data: Data) -> Data? {
        for case (3, .bytes(let layer)) in fields(data) {
            let isRoads = fields(layer).contains { field, value in
                if field == 1, case .bytes(let name) = value { return name.elementsEqual("transportation".utf8) }
                return false
            }
            guard isRoads else { continue }
            var result = Data([3 << 3 | 2]), length = layer.count
            repeat {
                result.append(UInt8(length & 127) | (length > 127 ? 128 : 0))
                length >>= 7
            } while length > 0
            result.append(layer)
            return result
        }
        return nil
    }

    /// Whether and how a bicycle may use a way with these attributes: `nil` if not at all. The
    /// factors are a first guess (`docs/SPIKE-ROUTING.md`); the tiles keep less than OpenStreetMap,
    /// such as no exception for bicycles in a one-way street.
    static func bicycle(_ tags: [String: String]) -> (factor: Double, direction: Int)? {
        let bicycle = tags["bicycle"] ?? ""
        let isAllowed = ["yes", "designated", "permissive"].contains(bicycle)
        if ["no", "dismount", "use_sidepath"].contains(bicycle) { return nil }
        if tags["access"] == "no", !isAllowed { return nil }
        var factor: Double
        switch (tags["class"] ?? "", tags["subclass"] ?? "") {
        case ("path", "cycleway"): factor = 1
        case ("path", "path"): factor = 1.3
        case ("path", "footway"), ("path", "pedestrian"), ("path", "bridleway"):
            guard isAllowed else { return nil }
            factor = 1.5
        case ("minor", _), ("service", _): factor = 1.15
        case ("track", _): factor = 1.2
        case ("tertiary", _): factor = 1.3
        case ("secondary", _): factor = 1.8
        case ("primary", _): factor = 2.5
        // Motorways, trunk roads, building sites, steps, rails and whatever is new.
        default: return nil
        }
        if bicycle == "designated" { factor = min(factor, 1.1) }
        if tags["surface"] == "unpaved" { factor *= 1.3 }
        let oneway = Int(tags["oneway"] ?? "") ?? 0
        return (factor, oneway.signum())
    }

    /// Cuts off the margin around the tile, which the neighbouring tile holds as well.
    static func clip(_ line: [SIMD2<Double>]) -> [[SIMD2<Double>]] {
        var pieces: [[SIMD2<Double>]] = [], piece: [SIMD2<Double>] = []
        func close() {
            if piece.count > 1 { pieces.append(piece) }
            piece = []
        }
        for (a, b) in zip(line, line.dropFirst()) {
            let step = b - a
            var low = 0.0, high = 1.0, isOutside = false
            for (towards, room) in [(-step.x, a.x), (step.x, extent - a.x), (-step.y, a.y), (step.y, extent - a.y)] {
                if towards == 0 {
                    if room < 0 { isOutside = true }
                } else if towards < 0 {
                    low = max(low, room / towards)
                } else {
                    high = min(high, room / towards)
                }
            }
            guard !isOutside, low <= high else {
                close()
                continue
            }
            let start = a + step * low
            if piece.last != start {
                close()
                piece = [start]
            }
            piece.append(a + step * high)
        }
        close()
        return pieces
    }

    // MARK: - The protocol buffer

    /// The line strings of a feature's drawing commands: move to, line to, each with a count and
    /// pairs of steps from the last place.
    private static func parts(_ commands: [UInt64]) -> [[SIMD2<Double>]] {
        var result: [[SIMD2<Double>]] = [], position = SIMD2<Double>(0, 0), index = 0
        while index < commands.count {
            let command = commands[index] & 7
            // Never more than the numbers that follow, whatever the count claims.
            let count = Int(min(commands[index] >> 3, UInt64((commands.count - index - 1) / 2)))
            index += 1
            guard command == 1 || command == 2 else { continue }
            for _ in 0..<count {
                position.x += Double(signed(commands[index]))
                position.y += Double(signed(commands[index + 1]))
                index += 2
                if command == 1 {
                    result.append([position])
                } else if !result.isEmpty {
                    result[result.count - 1].append(position)
                }
            }
        }
        return result
    }

    private static func signed(_ number: UInt64) -> Int64 {
        Int64(bitPattern: number >> 1) ^ -Int64(number & 1)
    }

    /// An attribute's value as text; numbers as their digits.
    private static func text(_ data: Data) -> String {
        for (field, value) in fields(data) {
            switch value {
            case .bytes(let bytes): return String(decoding: bytes, as: UTF8.self)
            case .number(let number):
                if field == 4 { return String(Int64(bitPattern: number)) }
                if field == 5 { return String(number) }
                if field == 6 { return String(signed(number)) }
                return ""
            }
        }
        return ""
    }

    private enum Value {
        case number(UInt64)
        case bytes(Data)
    }

    private static func varint(_ data: Data, _ index: inout Data.Index) -> UInt64? {
        var result: UInt64 = 0, shift: UInt64 = 0
        while index < data.endIndex, shift < 64 {
            let byte = data[index]
            index += 1
            result |= UInt64(byte & 127) << shift
            if byte < 128 { return result }
            shift += 7
        }
        return nil
    }

    private static func varints(_ data: Data) -> [UInt64] {
        var index = data.startIndex, result: [UInt64] = []
        while index < data.endIndex, let number = varint(data, &index) { result.append(number) }
        return result
    }

    /// The fields of a message; reading stops at the first that does not fit.
    private static func fields(_ data: Data) -> [(Int, Value)] {
        var index = data.startIndex, result: [(Int, Value)] = []
        while index < data.endIndex, let key = varint(data, &index) {
            let field = Int(truncatingIfNeeded: key >> 3)
            switch key & 7 {
            case 0:
                guard let number = varint(data, &index) else { return result }
                result.append((field, .number(number)))
            case 2:
                guard let length = varint(data, &index), length <= data.endIndex - index else { return result }
                let end = index + Int(length)
                result.append((field, .bytes(data[index..<end])))
                index = end
            case 1, 5:
                let length = key & 7 == 1 ? 8 : 4
                guard length <= data.endIndex - index else { return result }
                index += length
            default:
                return result
            }
        }
        return result
    }
}
