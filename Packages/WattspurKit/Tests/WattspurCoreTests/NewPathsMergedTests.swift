import Foundation
import Testing
@testable import WattspurCore

@Suite("New paths of a merged ride")
struct NewPathsMergedTests {
    private func result(_ route: Double, _ new: Double) -> NewPaths.Result {
        NewPaths.Result(routeLength: route, newLength: new,
                        stretches: [[RoutePoint(latitude: 50, longitude: 9)]])
    }

    @Test("the parts add up: lengths, new lengths and stretches")
    func adds() throws {
        let merged = try #require(NewPaths.Result.merged([result(1000, 100), nil, result(3000, 900)]))
        #expect(merged.routeLength == 4000)
        #expect(merged.newLength == 1000)
        #expect(merged.stretches.count == 2)
        #expect(merged.share == 0.25)
    }

    @Test("no part with a result gives no result")
    func none() {
        #expect(NewPaths.Result.merged([]) == nil)
        #expect(NewPaths.Result.merged([nil, nil]) == nil)
    }
}
