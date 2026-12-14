import Foundation
import Testing
@testable import WattspurCore
@testable import WattspurKit

@Suite("Route search")
struct RouteSearchTests {
    private let line = OverviewRoute(segments: [(0...100).map { RoutePoint(latitude: 50 + Double($0) * 0.0002, longitude: 9) }])

    @Test("A search about a ride or a saved route, and the hits as the filter is now")
    func search() throws {
        var index = RouteIndex()
        let a = UUID(), b = UUID(), c = UUID()
        index.insert(a, route: line)
        index.insert(b, route: line)
        index.insert(c, route: OverviewRoute(segments: [line.segments[0].reversed()]))

        var filter = SimilarRidesFilter(referenceID: a, threshold: 0.8)
        filter.includeReverse = true
        let outcome = RouteSearch.run(filter.query, key: 7, route: nil, in: index)
        #expect(outcome.referenceHasRoute && outcome.key == 7)
        #expect(Set(try #require(filter.hits(from: outcome)).map(\.id)) == [b, c])
        filter.includeReverse = false
        #expect(filter.hits(from: outcome)?.map(\.id) == [b])
        #expect(SimilarRidesFilter(referenceID: b, threshold: 0.8).hits(from: outcome) == nil)
        #expect(filter.hits(from: nil) == nil)

        let saved = SimilarRidesFilter(routeID: UUID(), threshold: 0.9, includeReverse: false)
        #expect(RouteSearch.run(saved.query, key: 1, route: line, in: index).hits.count == 2)
        #expect(!RouteSearch.run(saved.query, key: 1, route: nil, in: index).referenceHasRoute)
        #expect(!RouteSearch.run(SimilarRidesFilter(referenceID: UUID(), threshold: 0.9).query, key: 1,
                                 route: nil, in: index).referenceHasRoute)
    }
}
