import Foundation

/// An invented vector tile for the tests of the way back to the route (B-414): just enough of the
/// Mapbox Vector Tile format to write lines with their attributes.
enum MadeUpTile {
    struct Way {
        var tags: [String: String]
        /// Places in the units of the tile, 0 … 4096.
        var places: [(Int, Int)]

        init(_ tags: [String: String], _ places: [(Int, Int)]) {
            self.tags = tags
            self.places = places
        }
    }

    static func data(_ ways: [Way], layer: String = "transportation") -> Data {
        var keys: [String] = [], values: [String] = [], features = Data()
        for way in ways {
            var tags: [UInt64] = []
            for (key, value) in way.tags.sorted(by: { $0.key < $1.key }) {
                if !keys.contains(key) { keys.append(key) }
                if !values.contains(value) { values.append(value) }
                tags += [UInt64(keys.firstIndex(of: key)!), UInt64(values.firstIndex(of: value)!)]
            }
            var commands: [UInt64] = [], last = (0, 0)
            for (index, place) in way.places.enumerated() {
                if index == 0 { commands.append(1 << 3 | 1) }
                if index == 1 { commands.append(UInt64(way.places.count - 1) << 3 | 2) }
                commands += [zigzag(place.0 - last.0), zigzag(place.1 - last.1)]
                last = place
            }
            let feature = message(2, Data(tags.flatMap(varint))) + Data(varint(3 << 3) + varint(2))
                + message(4, Data(commands.flatMap(varint)))
            features += message(2, feature)
        }
        var body = message(1, Data(layer.utf8)) + features
        for key in keys { body += message(3, Data(key.utf8)) }
        for value in values { body += message(4, message(1, Data(value.utf8))) }
        return message(3, body)
    }

    private static func zigzag(_ number: Int) -> UInt64 {
        UInt64(bitPattern: Int64((number << 1) ^ (number >> 63)))
    }

    private static func varint(_ number: UInt64) -> [UInt8] {
        var rest = number, bytes: [UInt8] = []
        repeat {
            bytes.append(UInt8(rest & 127) | (rest > 127 ? 128 : 0))
            rest >>= 7
        } while rest > 0
        return bytes
    }

    private static func message(_ field: UInt64, _ body: Data) -> Data {
        Data(varint(field << 3 | 2) + varint(UInt64(body.count))) + body
    }
}
