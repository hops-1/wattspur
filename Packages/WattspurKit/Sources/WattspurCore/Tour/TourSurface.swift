import Foundation

/// A way out of a vector tile with what is known of its surface (B-420).
public struct SurfaceWay: Sendable, Equatable {
    /// The tiles know no more than these two (`docs/SPIKE-UNTERGRUND.md`); cobbles count as paved.
    public enum Surface: Sendable, Equatable {
        case paved, unpaved
    }

    /// Places on the whole world at zoom 14, like `RoadLine.points`.
    public var points: [SIMD2<Double>]
    /// `nil` where OpenStreetMap does not say.
    public var surface: Surface?

    public init(points: [SIMD2<Double>], surface: Surface?) {
        self.points = points
        self.surface = surface
    }
}

/// How much of a planned tour is paved, unpaved or unknown (B-420): every 10 metres the nearest way
/// within 15 metres that runs the same way, then smoothed, so that a crossing way or a single stray
/// match does not count. Nothing is guessed: without a way or without its surface it stays unknown.
/// Works on the device; call it off the main thread for a long tour.
public struct TourSurface: Sendable, Equatable {
    public var paved: Double
    public var unpaved: Double
    public var unknown: Double

    public var total: Double { paved + unpaved + unknown }

    /// Whole percents of paved, unpaved and unknown that add up to 100: the largest remainders are
    /// rounded up. All 0 without a length.
    public var percents: [Int] {
        guard total > 0 else { return [0, 0, 0] }
        let exact = [paved, unpaved, unknown].map { $0 / total * 100 }
        var result = exact.map { Int($0) }
        let byRemainder = exact.indices.sorted { exact[$0] - Double(result[$0]) > exact[$1] - Double(result[$1]) }
        for index in byRemainder.prefix(100 - result.reduce(0, +)) { result[index] += 1 }
        return result
    }

    /// Metres between the places looked at.
    static let step = 10.0
    /// A way further from the line than this is not the one ridden.
    static let reach = 15.0
    /// The most a way's direction may differ from the line's, as its cosine (35°).
    static let alignment = 0.82
    /// A leg longer than this is no way drawn between two points and does not count.
    static let maximumLeg = 5000.0
    /// The places either side that have a say in each place's surface.
    static let smoothing = 2

    public init(paved: Double = 0, unpaved: Double = 0, unknown: Double = 0) {
        self.paved = paved
        self.unpaved = unpaved
        self.unknown = unknown
    }

    public init(tour: [PlannedTour.Point], ways: [SurfaceWay]) {
        self.init()
        let samples = Self.samples(of: tour)
        guard !samples.isEmpty else { return }

        // Only what lies along the tour is indexed: the ways of 2 km either side are far more.
        var grid: [Cell: [(a: SIMD2<Double>, b: SIMD2<Double>, surface: SurfaceWay.Surface?)]] = [:]
        var near: Set<Cell> = []
        for sample in samples {
            let cell = Cell(sample.place)
            for x in -1...1 {
                for y in -1...1 { near.insert(Cell(x: cell.x + x, y: cell.y + y)) }
            }
        }
        for way in ways {
            for (a, b) in zip(way.points, way.points.dropFirst()) {
                let low = Cell(pointwiseMin(a, b)), high = Cell(pointwiseMax(a, b))
                for x in low.x...high.x {
                    for y in low.y...high.y where near.contains(Cell(x: x, y: y)) {
                        grid[Cell(x: x, y: y), default: []].append((a, b, way.surface))
                    }
                }
            }
        }

        let found: [SurfaceWay.Surface?] = samples.map { sample in
            let radius = Self.reach / sample.metresPerUnit
            let low = Cell(sample.place - radius), high = Cell(sample.place + radius)
            var best = radius * radius
            var surface: SurfaceWay.Surface?
            for x in low.x...high.x {
                for y in low.y...high.y {
                    for segment in grid[Cell(x: x, y: y)] ?? [] {
                        let step = segment.b - segment.a
                        let length = (step * step).sum()
                        guard length > 0,
                              abs((step * sample.direction).sum()) / length.squareRoot() >= Self.alignment
                        else { continue }
                        let share = min(max(((sample.place - segment.a) * step).sum() / length, 0), 1)
                        let off = sample.place - (segment.a + step * share)
                        let distance = (off * off).sum()
                        if distance <= best {
                            best = distance
                            surface = segment.surface
                        }
                    }
                }
            }
            return surface
        }

        for (index, sample) in samples.enumerated() {
            let window = found[max(0, index - Self.smoothing)...min(found.count - 1, index + Self.smoothing)]
            // What most places around say; where they are even, what was found here.
            var surface = found[index]
            var most = window.count { $0 == surface }
            for other in [SurfaceWay.Surface.paved, .unpaved, nil] {
                let count = window.count { $0 == other }
                if count > most { (surface, most) = (other, count) }
            }
            switch surface {
            case .paved: paved += sample.metres
            case .unpaved: unpaved += sample.metres
            case nil: unknown += sample.metres
            }
        }
    }

    /// A square of the index, wider than `reach` anywhere a tour may be.
    private struct Cell: Hashable {
        static let size = 128.0
        var x: Int
        var y: Int

        init(x: Int, y: Int) {
            self.x = x
            self.y = y
        }

        init(_ place: SIMD2<Double>) {
            x = Int((place.x / Self.size).rounded(.down))
            y = Int((place.y / Self.size).rounded(.down))
        }
    }

    private struct Sample {
        var place: SIMD2<Double>
        /// Of length 1.
        var direction: SIMD2<Double>
        /// The metres of the tour it stands for.
        var metres: Double
        var metresPerUnit: Double
    }

    /// The middle of every piece of `step` metres of the line, or shorter.
    private static func samples(of tour: [PlannedTour.Point]) -> [Sample] {
        let size = pow(2, Double(RoadTile.zoom)) * RoadTile.extent
        func place(_ point: PlannedTour.Point) -> SIMD2<Double> {
            let latitude = point.latitude * .pi / 180
            return SIMD2((point.longitude + 180) / 360 * size, (1 - asinh(tan(latitude)) / .pi) / 2 * size)
        }
        // The edges of the world map are no place to ride.
        let line = tour.filter { abs($0.latitude) <= 85 && abs($0.longitude) <= 180 }
        var samples: [Sample] = []
        for (a, b) in zip(line, line.dropFirst()) {
            let metres = GPXGeo.distance(a.latitude, a.longitude, b.latitude, b.longitude)
            guard metres > 0, metres <= maximumLeg else { continue }
            let from = place(a), leg = place(b) - from
            let length = (leg * leg).sum().squareRoot()
            guard length > 0 else { continue }
            let parts = max(1, Int((metres / step).rounded(.up)))
            let metresPerUnit = 40_075_016.686 * cos(a.latitude * .pi / 180) / size
            for part in 0..<parts {
                samples.append(Sample(place: from + leg * ((Double(part) + 0.5) / Double(parts)),
                                      direction: leg / length, metres: metres / Double(parts),
                                      metresPerUnit: metresPerUnit))
            }
        }
        return samples
    }
}
