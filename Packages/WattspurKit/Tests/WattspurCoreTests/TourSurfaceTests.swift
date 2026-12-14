import Foundation
import Testing
@testable import WattspurCore

/// Invented tiles and tours only. One unit of a tile is about 0.37 m at this latitude.
@Suite("Surface of a planned tour (B-420)")
struct TourSurfaceTests {
    private let x = 8600
    private let y = 5500

    private func ways(_ list: [MadeUpTile.Way], tile: Int = 0) -> [SurfaceWay] {
        RoadTile.surfaceWays(MadeUpTile.data(list), x: x + tile, y: y)
    }

    private func road(_ surface: String?, _ places: [(Int, Int)], kind: String = "minor") -> MadeUpTile.Way {
        var tags = ["class": kind]
        tags["surface"] = surface
        return MadeUpTile.Way(tags, places)
    }

    /// A tour through the given places of the first tile.
    private func tour(_ places: [(Double, Double)]) -> [PlannedTour.Point] {
        let origin = SIMD2(Double(x), Double(y)) * RoadTile.extent
        return places.map { RoadTile.coordinate(origin + SIMD2($0.0, $0.1)) }
    }

    @Test("Paved, unpaved and unknown add up to the tour")
    func shares() {
        let ways = ways([road("paved", [(0, 1000), (1000, 1000)]),
                         road("unpaved", [(1000, 1000), (2000, 1000)], kind: "track"),
                         road(nil, [(2000, 1000), (3000, 1000)])])
        let line = tour([(0, 1000), (3000, 1000)])
        let result = TourSurface(tour: line, ways: ways)
        let third = result.total / 3
        #expect(abs(result.total - PlannedTour(name: "", points: line, source: .gpx).distance) < 1)
        #expect(abs(result.paved - third) < 20)
        #expect(abs(result.unpaved - third) < 20)
        #expect(abs(result.unknown - third) < 20)
    }

    @Test("The nearer of two ways side by side counts")
    func parallel() {
        // 25 units are about 9 m.
        let ways = ways([road("unpaved", [(0, 1025), (3000, 1025)], kind: "path"),
                         road("paved", [(0, 1000), (3000, 1000)])])
        let result = TourSurface(tour: tour([(0, 1003), (3000, 1003)]), ways: ways)
        #expect(result.paved == result.total)
    }

    @Test("Crossing ways and ways further than 15 m do not count")
    func crossingAndFar() {
        let ways = ways([road("unpaved", [(1500, 0), (1500, 4000)]),
                         road("paved", [(0, 1100), (3000, 1100)])])
        let result = TourSurface(tour: tour([(0, 1000), (3000, 1000)]), ways: ways)
        #expect(result.unknown == result.total)
        #expect(result.total > 0)
    }

    @Test("A tour runs on across the edge of a tile")
    func edge() {
        let ways = ways([road("paved", [(2000, 500), (4160, 500)])])
            + ways([road("paved", [(-64, 500), (2000, 500)])], tile: 1)
        let result = TourSurface(tour: tour([(2000, 500), (6000, 500)]), ways: ways)
        #expect(result.paved == result.total)
    }

    @Test("Ways a bicycle may not use still say their surface; rails and motorways are left out")
    func kinds() {
        let ways = ways([road("paved", [(0, 0), (100, 0)], kind: "trunk"),
                         road("unpaved", [(0, 10), (100, 10)], kind: "path"),
                         road("paved", [(0, 20), (100, 20)], kind: "rail"),
                         road("paved", [(0, 30), (100, 30)], kind: "motorway"),
                         road("paved", [(0, 40), (100, 40)], kind: "minor_construction")])
        #expect(ways.map(\.surface) == [.paved, .unpaved])
    }

    @Test("The percents add up to 100")
    func percents() {
        #expect(TourSurface(paved: 1, unpaved: 1, unknown: 1).percents == [34, 33, 33])
        #expect(TourSurface(paved: 995, unpaved: 5, unknown: 0).percents.reduce(0, +) == 100)
        #expect(TourSurface(paved: 7).percents == [100, 0, 0])
        #expect(TourSurface().percents == [0, 0, 0])
    }

    @Test("Without a line or without ways nothing is made up")
    func empty() {
        #expect(TourSurface(tour: [], ways: []).total == 0)
        #expect(TourSurface(tour: tour([(0, 0)]), ways: []).total == 0)
        let result = TourSurface(tour: tour([(0, 0), (1000, 0)]), ways: [])
        #expect(result.unknown == result.total && result.total > 0)
    }
}
