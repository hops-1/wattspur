import Foundation

/// The vector tiles around a planned tour, which hold the ways for the way back (B-416).
public struct RoadArea: Sendable, Equatable {
    /// A tile at `RoadTile.zoom`.
    public struct Tile: Sendable, Hashable, Comparable {
        public var x: Int
        public var y: Int

        public init(x: Int, y: Int) {
            self.x = x
            self.y = y
        }

        public static func < (a: Tile, b: Tile) -> Bool { (a.x, a.y) < (b.x, b.y) }
    }

    /// Metres loaded either side of the tour.
    public static let margin = 2000.0
    /// The operator of the tiles allows 3000 tiles and 50 MB a download. A tile takes about 90 KB in
    /// a town and less in the country, so past 1000 tiles (some 400 km) a download would hardly fit
    /// the 50 MB and is not started. `RoadDownload` stops at 50 MB in any case.
    public static let maximumTiles = 1000
    /// For the size shown before loading; measured in a town, the country has less.
    public static let typicalBytesPerTile = 90_000

    public var tiles: [Tile]

    /// What the ways of a tour are kept under: another line, another key.
    public static func key(of tour: [PlannedTour.Point]) -> String {
        PlannedTour(name: "", points: tour, source: .gpx).contentKey
    }

    /// The tiles within `margin` of the tour; empty for a tour without a line.
    public init(tour: [PlannedTour.Point]) {
        var found: Set<Tile> = []
        let count = 1 << RoadTile.zoom
        func tile(_ latitude: Double, _ longitude: Double) -> Tile {
            let limited = min(max(latitude, -85), 85) * .pi / 180
            let x = (longitude + 180) / 360 * Double(count)
            let y = (1 - asinh(tan(limited)) / .pi) / 2 * Double(count)
            return Tile(x: min(max(Int(x.rounded(.down)), 0), count - 1),
                        y: min(max(Int(y.rounded(.down)), 0), count - 1))
        }
        func add(_ latitude: Double, _ longitude: Double) {
            guard latitude.isFinite, longitude.isFinite, abs(latitude) <= 90, abs(longitude) <= 180 else { return }
            let north = Self.margin / 111_195, east = north / max(cos(latitude * .pi / 180), 0.1)
            let low = tile(latitude + north, longitude - east), high = tile(latitude - north, longitude + east)
            for x in low.x...max(low.x, high.x) {
                for y in low.y...max(low.y, high.y) { found.insert(Tile(x: x, y: y)) }
            }
        }
        for point in tour.prefix(1) { add(point.latitude, point.longitude) }
        // Every 500 metres along the line, far closer than the margin is wide.
        for (a, b) in zip(tour, tour.dropFirst()) {
            let metres = GPXGeo.distance(a.latitude, a.longitude, b.latitude, b.longitude)
            guard metres.isFinite else { continue }
            let steps = max(1, min(10_000, Int((metres / 500).rounded(.up))))
            for step in 1...steps {
                let share = Double(step) / Double(steps)
                add(a.latitude + (b.latitude - a.latitude) * share, a.longitude + (b.longitude - a.longitude) * share)
            }
            // A line that jumps about is no tour to load tiles for.
            if found.count > 4 * Self.maximumTiles { break }
        }
        tiles = found.sorted()
    }

    public var isTooLarge: Bool { tiles.count > Self.maximumTiles }
    public var typicalBytes: Int { min(tiles.count * Self.typicalBytesPerTile, RoadDownload.maximumBytes) }
}
