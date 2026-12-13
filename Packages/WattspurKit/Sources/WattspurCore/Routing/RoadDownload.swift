import Foundation

/// Loads the ways around a tour from OpenFreeMap (B-416), within what its operator allows
/// (`docs/SPIKE-UNTERGRUND.md`): only when the rider asks, at most 3000 tiles and 50 MB, four
/// requests at a time and a User-Agent of its own without a name or a contact.
public struct RoadDownload: Sendable {
    public enum Failure: Error, Equatable {
        /// No network, or the server cannot be reached.
        case unreachable
        /// The server answered with something else than tiles.
        case server
        /// The tour needs more than may be loaded at once, or has no line.
        case tooLarge
    }

    /// How a request is sent; the tests put a pretend server here.
    public typealias Send = @Sendable (URLRequest) async throws -> (Data, URLResponse)

    public static let host = "tiles.openfreemap.org"
    /// The credit the data asks for, the same in every language.
    public static let credit = "OpenFreeMap © OpenMapTiles Data from OpenStreetMap"
    /// Names the address of the current tiles.
    public static let index = URL(string: "https://tiles.openfreemap.org/planet")!
    static let maximumBytes = 50_000_000
    static let parallel = 4

    private let userAgent: String
    private let send: Send

    public init(userAgent: String = "Wattspur/\(AppInfo.version)", send: @escaping Send = Self.ephemeral) {
        self.userAgent = userAgent
        self.send = send
    }

    /// Sends without cache and cookies: what is kept, the app keeps itself.
    public static let ephemeral: Send = { request in
        try await session.data(for: request)
    }

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 20
        configuration.httpMaximumConnectionsPerHost = parallel
        return URLSession(configuration: configuration)
    }()

    /// The road layer of every tile of the area, all of them or an error. A tile without roads has
    /// empty data. `progress` hears how many tiles are done.
    public func roads(in area: RoadArea, progress: @Sendable (Int, Int) async -> Void = { _, _ in })
        async throws -> [RoadArea.Tile: Data] {
        guard !area.tiles.isEmpty, !area.isTooLarge else { throw Failure.tooLarge }
        let template = try await template()
        var result: [RoadArea.Tile: Data] = [:], received = 0
        try await withThrowingTaskGroup(of: (RoadArea.Tile, Data).self) { group in
            var waiting = area.tiles.makeIterator()
            func loadNext() throws {
                guard let tile = waiting.next() else { return }
                let address = template.replacingOccurrences(of: "{z}", with: String(RoadTile.zoom))
                    .replacingOccurrences(of: "{x}", with: String(tile.x))
                    .replacingOccurrences(of: "{y}", with: String(tile.y))
                guard let url = URL(string: address) else { throw Failure.server }
                group.addTask { (tile, try await data(from: url)) }
            }
            for _ in 0..<Self.parallel { try loadNext() }
            while let (tile, data) = try await group.next() {
                received += data.count
                guard received <= Self.maximumBytes else { throw Failure.tooLarge }
                result[tile] = RoadTile.roads(of: data) ?? Data()
                await progress(result.count, area.tiles.count)
                try loadNext()
            }
        }
        return result
    }

    /// The address of a tile with `{z}`, `{x}` and `{y}`; only on the expected server.
    private func template() async throws -> String {
        struct Index: Decodable { var tiles: [String] }
        let data = try await data(from: Self.index)
        guard let address = (try? JSONDecoder().decode(Index.self, from: data))?.tiles.first,
              address.hasPrefix("https://\(Self.host)/"),
              ["{z}", "{x}", "{y}"].allSatisfy(address.contains) else { throw Failure.server }
        return address
    }

    private func data(from url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        let data: Data, response: URLResponse
        do {
            (data, response) = try await send(request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw Failure.unreachable
        }
        // 204: a tile with nothing in it. A redirect to another server does not count.
        guard let http = response as? HTTPURLResponse, [200, 204].contains(http.statusCode),
              http.url?.host() == Self.host else { throw Failure.server }
        return data
    }
}
