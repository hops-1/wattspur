import Foundation
import SwiftData
import Testing
@testable import WattspurKit
@testable import WattspurCore

@Suite("Filter of similar rides")
struct SimilarRidesFilterTests {
    @Test("a filter for a ride knows the ride, not a route, and its query repeats it")
    func rideSubject() {
        let id = UUID()
        let filter = SimilarRidesFilter(referenceID: id, threshold: 0.8)
        #expect(filter.referenceID == id)
        #expect(filter.routeID == nil)
        #expect(!filter.includeReverse)
        #expect(filter.query == .init(subject: .ride(id), threshold: 0.8, includeReverse: false))
    }

    @Test("a filter for a saved route knows the route and the direction")
    func routeSubject() {
        let id = UUID()
        var filter = SimilarRidesFilter(routeID: id, threshold: 0.7, includeReverse: true)
        #expect(filter.routeID == id)
        #expect(filter.referenceID == nil)
        #expect(filter.query.includeReverse)
        filter.sort = .date
        #expect(filter.query == .init(subject: .route(id), threshold: 0.7, includeReverse: true))
    }

    @Test("two queries differ when the threshold differs")
    func queriesDiffer() {
        let id = UUID()
        let a = SimilarRidesFilter(referenceID: id, threshold: 0.8).query
        let b = SimilarRidesFilter(referenceID: id, threshold: 0.9).query
        #expect(a != b)
    }
}
