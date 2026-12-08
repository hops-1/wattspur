import Foundation
import Testing
@testable import WattspurCore

@Suite("Dismissed route suggestions")
struct RouteSuggestionDismissalTests {
    private func suggestion(_ members: [UUID]) -> RouteGrouping.Suggestion {
        RouteGrouping.Suggestion(reference: members[0], members: members, meanScore: 0.9)
    }

    @Test("a dismissed suggestion keeps all its rides, once each")
    func adds() {
        let a = UUID(), b = UUID(), c = UUID()
        var raw = DismissedRouteSuggestions.adding(suggestion([a, b]), to: "")
        raw = DismissedRouteSuggestions.adding(suggestion([b, c]), to: raw)
        #expect(DismissedRouteSuggestions.ids(raw) == [a, b, c])
        #expect(raw.split(separator: ",").count == 3)
    }

    @Test("text that is no id is skipped")
    func skipsNoise() {
        let a = UUID()
        #expect(DismissedRouteSuggestions.ids("nonsense,\(a.uuidString),,") == [a])
        #expect(DismissedRouteSuggestions.ids("").isEmpty)
    }

    @Test("past the limit the oldest are forgotten")
    func limit() {
        let many = (0..<(DismissedRouteSuggestions.limit + 5)).map { _ in UUID() }
        let raw = DismissedRouteSuggestions.adding(suggestion(many), to: "")
        let kept = DismissedRouteSuggestions.ids(raw)
        #expect(kept.count == DismissedRouteSuggestions.limit)
        #expect(!kept.contains(many[0]))
        #expect(kept.contains(many[many.count - 1]))
    }
}
