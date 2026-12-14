import Foundation
import Testing
import WattspurCore
@testable import WattspurKit

/// The ways around tours on the device (B-416), in a folder of its own for each test.
struct RoadDataStoreTests {
    private let root = URL.temporaryDirectory.appending(path: "road-data-\(UUID().uuidString)", directoryHint: .isDirectory)
    private var store: RoadDataStore { RoadDataStore(root: root) }
    private let tour = UUID(), day: TimeInterval = 86_400
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    /// The layer `transportation` with one street, written by hand: the tile helper is the core's.
    private let roads: [RoadArea.Tile: Data] = {
        func message(_ field: UInt8, _ body: [UInt8]) -> [UInt8] { [field << 3 | 2, UInt8(body.count)] + body }
        let feature = message(2, [0, 0]) + [3 << 3, 2] + message(4, [9, 0, 0, 10, 200, 1, 0])
        let layer = message(1, Array("transportation".utf8)) + message(2, feature)
            + message(3, Array("class".utf8)) + message(4, message(1, Array("minor".utf8)))
        return [RoadArea.Tile(x: 8600, y: 5400): Data(message(3, layer)), RoadArea.Tile(x: 8601, y: 5400): Data()]
    }()

    @Test func keepsAndReadsWhatWasLoaded() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        #expect(store.info(for: tour, key: "a") == nil)
        try store.save(roads, for: tour, key: "a", now: start)
        let info = try #require(store.info(for: tour, key: "a"))
        #expect(info.tiles == 2 && info.bytes > 0 && info.usedAt == start)
        #expect(store.lines(for: tour, key: "a", now: start)?.count == 1)
    }

    @Test func readingTheSurfaceDoesNotCountAsUse() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        #expect(store.surfaceWays(for: tour, key: "a") == nil)
        try store.save(roads, for: tour, key: "a", now: start)
        #expect(store.surfaceWays(for: tour, key: "a")?.count == 1)
        #expect(store.surfaceWays(for: tour, key: "changed") == nil)
        #expect(store.info(for: tour, key: "a")?.usedAt == start)
    }

    @Test func dataOfAnotherLineDoesNotCount() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try store.save(roads, for: tour, key: "a", now: start)
        #expect(store.info(for: tour, key: "changed") == nil)
        #expect(store.lines(for: tour, key: "changed") == nil)
    }

    @Test func goesAfterThirtyDaysWithoutUse() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try store.save(roads, for: tour, key: "a", now: start)
        store.cleanUp(keeping: [tour], now: start + 29 * day)
        #expect(store.info(for: tour, key: "a") != nil)
        // Navigating with it counts as use.
        _ = store.lines(for: tour, key: "a", now: start + 29 * day)
        store.cleanUp(keeping: [tour], now: start + 58 * day)
        #expect(store.info(for: tour, key: "a") != nil)
        store.cleanUp(keeping: [tour], now: start + 60 * day)
        #expect(store.info(for: tour, key: "a") == nil)
    }

    @Test func goesWithTheTourAndOnRemove() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let other = UUID()
        try store.save(roads, for: tour, key: "a", now: start)
        try store.save(roads, for: other, key: "b", now: start)
        store.cleanUp(keeping: [other], now: start)
        #expect(store.info(for: tour, key: "a") == nil)
        #expect(store.info(for: other, key: "b") != nil)
        store.remove(other)
        #expect(store.info(for: other, key: "b") == nil)
    }

    @Test func clearsWhatABrokenOffSaveLeft() throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let left = root.appending(path: "new-left", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: left, withIntermediateDirectories: true)
        store.cleanUp(keeping: [], now: start)
        #expect(!FileManager.default.fileExists(atPath: left.path))
    }
}
