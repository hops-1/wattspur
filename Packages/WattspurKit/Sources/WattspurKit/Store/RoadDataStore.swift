import Foundation
import WattspurCore

/// The ways around planned tours, kept on this device only (B-416): a folder per tour with the road
/// layer of its tiles. Not part of the library: neither the sync nor a backup takes them along. A
/// tour's data goes with the tour, on “Remove” and after `maximumAge` without use.
public struct RoadDataStore: Sendable {
    public struct Info: Codable, Sendable, Equatable {
        /// `PlannedRoute.contentKey`: data of another line does not count.
        public var tourKey: String
        public var loadedAt: Date
        /// When the data was loaded or navigated with for the last time.
        public var usedAt: Date
        public var tiles: Int
        public var bytes: Int
    }

    /// Thirty days (decided by Nils, 13 December 2026).
    public static let maximumAge: TimeInterval = 30 * 86_400
    private static let infoName = "info.json"

    private let root: URL

    public init(root: URL = URL.applicationSupportDirectory.appending(path: "RoadData", directoryHint: .isDirectory)) {
        self.root = root
    }

    private func folder(_ tour: UUID) -> URL { root.appending(path: tour.uuidString, directoryHint: .isDirectory) }

    /// What is kept for a tour, if it fits its line.
    public func info(for tour: UUID, key: String) -> Info? {
        info(in: folder(tour)).flatMap { $0.tourKey == key ? $0 : nil }
    }

    private func info(in folder: URL) -> Info? {
        (try? Data(contentsOf: folder.appending(path: Self.infoName)))
            .flatMap { try? JSONDecoder().decode(Info.self, from: $0) }
    }

    /// Keeps a download in place of what was there, all of it or nothing.
    public func save(_ roads: [RoadArea.Tile: Data], for tour: UUID, key: String, now: Date = .now) throws {
        let files = FileManager.default
        try files.createDirectory(at: root, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var excluded = root
        try excluded.setResourceValues(values)

        let new = root.appending(path: "new-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? files.removeItem(at: new) }
        try files.createDirectory(at: new, withIntermediateDirectories: false)
        for (tile, data) in roads where !data.isEmpty {
            try data.write(to: new.appending(path: "\(tile.x)-\(tile.y).pbf"))
        }
        let info = Info(tourKey: key, loadedAt: now, usedAt: now, tiles: roads.count,
                        bytes: roads.values.reduce(0) { $0 + $1.count })
        try JSONEncoder().encode(info).write(to: new.appending(path: Self.infoName))
        remove(tour)
        try files.moveItem(at: new, to: folder(tour))
    }

    /// The ways of a tour for navigating with them, which counts as use; `nil` without data.
    public func lines(for tour: UUID, key: String, now: Date = .now) -> [RoadLine]? {
        guard var info = info(for: tour, key: key),
              let lines = read(tour, RoadTile.lines) else { return nil }
        info.usedAt = now
        try? JSONEncoder().encode(info).write(to: folder(tour).appending(path: Self.infoName), options: .atomic)
        return lines
    }

    /// The ways of a tour with their surface (B-420); `nil` without data. Only looking at a tour
    /// does not count as use, so its ways still go after `maximumAge` without loading or navigating.
    public func surfaceWays(for tour: UUID, key: String) -> [SurfaceWay]? {
        guard info(for: tour, key: key) != nil else { return nil }
        return read(tour, RoadTile.surfaceWays)
    }

    /// What `tile` makes of each kept tile; `nil` if one cannot be read.
    private func read<Way>(_ tour: UUID, _ tile: (Data, Int, Int) -> [Way]) -> [Way]? {
        let folder = folder(tour)
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return nil }
        var ways: [Way] = []
        // In a fixed order, so the same data always gives the same result.
        for name in names.sorted() where name.hasSuffix(".pbf") {
            let place = name.dropLast(4).split(separator: "-").compactMap { Int($0) }
            guard place.count == 2, let data = try? Data(contentsOf: folder.appending(path: name)) else { return nil }
            ways += tile(data, place[0], place[1])
        }
        return ways
    }

    public func remove(_ tour: UUID) {
        try? FileManager.default.removeItem(at: folder(tour))
    }

    /// Removes the data of tours that are gone, what was not used for `maximumAge` and what a broken
    /// off download left. The app calls it as it starts, never during a recording.
    public func cleanUp(keeping tours: Set<UUID>, now: Date = .now) {
        let files = FileManager.default
        for name in (try? files.contentsOfDirectory(atPath: root.path)) ?? [] {
            let folder = root.appending(path: name, directoryHint: .isDirectory)
            if let tour = UUID(uuidString: name), tours.contains(tour), let info = info(in: folder),
               now.timeIntervalSince(info.usedAt) <= Self.maximumAge {
                continue
            }
            try? files.removeItem(at: folder)
        }
    }
}
