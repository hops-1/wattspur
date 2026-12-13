import Foundation
import Testing
@testable import WattspurCore

/// Which tiles a tour needs and how they are loaded (B-416), with a pretend server.
struct RoadDownloadTests {
    private func tour(_ east: Double) -> [PlannedTour.Point] {
        MadeUpRoute.points([.init(0, 0), .init(east, 0)])
    }

    /// Answers like the server and remembers what was asked.
    private actor Server {
        var requests: [URLRequest] = []
        var running = 0, most = 0
        var status = 200
        var template = "https://tiles.openfreemap.org/planet/v1/{z}/{x}/{y}.pbf"
        var tile = MadeUpTile.data([.init(["class": "minor"], [(0, 0), (100, 0)])])
        var offline = false
        var redirect: String?

        func set(status: Int = 200, template: String? = nil, tile: Data? = nil, offline: Bool = false,
                 redirect: String? = nil) {
            self.status = status
            if let template { self.template = template }
            if let tile { self.tile = tile }
            self.offline = offline
            self.redirect = redirect
        }

        func answer(_ request: URLRequest) async throws -> (Data, URLResponse) {
            requests.append(request)
            running += 1
            most = max(most, running)
            await Task.yield()
            running -= 1
            if offline { throw URLError(.notConnectedToInternet) }
            let isIndex = request.url == RoadDownload.index
            let url = redirect.flatMap { isIndex ? nil : URL(string: $0) } ?? request.url!
            let response = HTTPURLResponse(url: url, statusCode: isIndex ? 200 : status, httpVersion: nil,
                                           headerFields: nil)!
            return (isIndex ? Data("{\"tiles\":[\"\(template)\"]}".utf8) : tile, response)
        }

        nonisolated var download: RoadDownload {
            RoadDownload(userAgent: "test/1") { try await self.answer($0) }
        }
    }

    @Test func theTilesLieTwoKilometresAroundTheTour() {
        let area = RoadArea(tour: tour(10_000))
        // A tile is about 1.57 km wide at 50° north: 14 km by 4 km and the edges.
        #expect((27...48).contains(area.tiles.count))
        #expect(Set(area.tiles).count == area.tiles.count)
        #expect(!area.isTooLarge)
        #expect(RoadArea(tour: []).tiles.isEmpty)
        #expect(RoadArea(tour: tour(1_000_000)).isTooLarge)
    }

    @Test func loadsTheRoadsOfEveryTileFourAtATime() async throws {
        let server = Server(), area = RoadArea(tour: tour(3000))
        let roads = try await server.download.roads(in: area)
        #expect(Set(roads.keys) == Set(area.tiles))
        let tile = try #require(area.tiles.first)
        #expect(RoadTile.lines(roads[tile] ?? Data(), x: tile.x, y: tile.y).count == 1)
        let requests = await server.requests
        #expect(requests.count == area.tiles.count + 1)
        #expect(requests.allSatisfy { $0.value(forHTTPHeaderField: "User-Agent") == "test/1" })
        #expect(requests.allSatisfy { $0.url?.host() == RoadDownload.host })
        #expect(await server.most <= 4)
    }

    @Test func onlyTheRoadLayerIsKept() {
        let both = MadeUpTile.data([.init([:], [(0, 0), (1, 1)])], layer: "water")
            + MadeUpTile.data([.init(["class": "minor"], [(0, 0), (100, 0)])])
        let roads = RoadTile.roads(of: both)
        #expect(roads != nil && roads!.count < both.count)
        #expect(RoadTile.lines(roads ?? Data(), x: 0, y: 0) == RoadTile.lines(both, x: 0, y: 0))
        #expect(RoadTile.roads(of: MadeUpTile.data([], layer: "water")) == nil)
    }

    @Test func offlineSaysUnreachable() async {
        let server = Server()
        await server.set(offline: true)
        await #expect(throws: RoadDownload.Failure.unreachable) {
            try await server.download.roads(in: RoadArea(tour: tour(1000)))
        }
    }

    @Test(arguments: [404, 429, 500])
    func anErrorOfTheServerGivesNothing(_ status: Int) async {
        let server = Server()
        await server.set(status: status)
        await #expect(throws: RoadDownload.Failure.server) {
            try await server.download.roads(in: RoadArea(tour: tour(1000)))
        }
    }

    @Test(arguments: ["https://example.com/{z}/{x}/{y}.pbf", "http://tiles.openfreemap.org/{z}/{x}/{y}.pbf",
                      "https://tiles.openfreemap.org/fixed.pbf"])
    func anAddressElsewhereIsNotFollowed(_ template: String) async {
        let server = Server()
        await server.set(template: template)
        await #expect(throws: RoadDownload.Failure.server) {
            try await server.download.roads(in: RoadArea(tour: tour(1000)))
        }
        #expect(await server.requests.count == 1)
    }

    @Test func aRedirectToAnotherServerDoesNotCount() async {
        let server = Server()
        await server.set(redirect: "https://example.com/tile.pbf")
        await #expect(throws: RoadDownload.Failure.server) {
            try await server.download.roads(in: RoadArea(tour: tour(1000)))
        }
    }

    @Test func stopsAtFiftyMegabytes() async {
        let server = Server()
        await server.set(tile: Data(count: 4_000_000))
        await #expect(throws: RoadDownload.Failure.tooLarge) {
            try await server.download.roads(in: RoadArea(tour: tour(20_000)))
        }
        #expect(await server.requests.count < 25)
    }

    @Test func aTooLongTourAsksNothing() async {
        let server = Server()
        await #expect(throws: RoadDownload.Failure.tooLarge) {
            try await server.download.roads(in: RoadArea(tour: tour(1_000_000)))
        }
        #expect(await server.requests.isEmpty)
    }

    @Test func aCancelledDownloadStaysCancelled() async {
        let download = RoadDownload(userAgent: "test/1") { _ in throw URLError(.cancelled) }
        await #expect(throws: CancellationError.self) { try await download.roads(in: RoadArea(tour: tour(1000))) }
    }
}
