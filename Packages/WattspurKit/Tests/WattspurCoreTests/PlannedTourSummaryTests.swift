import Foundation
import Testing
@testable import WattspurCore

/// The list of planned tours (B-373): the search and filter pills, the thinned preview and the
/// elevation profile. Invented points only.
@Suite("Planned tour list")
struct PlannedTourSummaryTests {
    /// A line north from 50.0/9.0, one point every `spacing` metres, heights from `ele`.
    private static func line(_ count: Int, spacing: Double = 50, ele: (Int) -> Double? = { 300 + Double($0) }) -> [PlannedTour.Point] {
        (0..<count).map { PlannedTour.Point(latitude: 50 + Double($0) * spacing / 111_195, longitude: 9, altitude: ele($0)) }
    }

    private static func summary(_ name: String, km: Double, loop: Bool = false, source: PlannedTour.Source = .komoot) -> PlannedTourSummary {
        PlannedTourSummary(id: UUID(), name: name, createdAt: .now, source: source, distance: km * 1000,
                           ascent: 100, descent: 100, isLoop: loop, pointCount: 10, preview: [])
    }

    @Test("The search finds the name without regard to case, and the pills narrow the list")
    func filter() {
        let tours = [Self.summary("Zum Stausee", km: 42, loop: true),
                     Self.summary("Über den Pass", km: 88, source: .gpx),
                     Self.summary("Bäckerrunde", km: 8, loop: true)]
        #expect(PlannedTourFilter().apply(tours).count == 3)
        #expect(!PlannedTourFilter().isActive)
        #expect(PlannedTourFilter(text: "stausee").apply(tours).map(\.name) == ["Zum Stausee"])
        #expect(PlannedTourFilter(text: "  ").apply(tours).count == 3)
        #expect(PlannedTourFilter(shape: .loop).apply(tours).map(\.name) == ["Zum Stausee", "Bäckerrunde"])
        #expect(PlannedTourFilter(shape: .oneWay).apply(tours).map(\.name) == ["Über den Pass"])
        #expect(PlannedTourFilter(distance: ValueLimits(lower: 50_000)).apply(tours).map(\.name) == ["Über den Pass"])
        #expect(PlannedTourFilter(source: .komoot).apply(tours).count == 2)
        let combined = PlannedTourFilter(text: "e", distance: ValueLimits(upper: 10_000), shape: .loop)
        #expect(combined.hasFilters && combined.isActive)
        #expect(combined.apply(tours).map(\.name) == ["Bäckerrunde"])
    }

    @Test("Length and ascent filter between two limits, both included; without heights an ascent limit hides a tour")
    func limits() {
        var flat = Self.summary("Ohne Höhen", km: 20)
        flat.ascent = nil
        var steep = Self.summary("Steil", km: 40)
        steep.ascent = 900
        let tours = [Self.summary("Kurz", km: 10), steep, flat]
        #expect(PlannedTourFilter(distance: ValueLimits(lower: 10_000, upper: 20_000)).apply(tours).map(\.name) == ["Kurz", "Ohne Höhen"])
        #expect(PlannedTourFilter(ascent: ValueLimits(lower: 500)).apply(tours).map(\.name) == ["Steil"])
        #expect(PlannedTourFilter(ascent: ValueLimits(upper: 100)).apply(tours).map(\.name) == ["Kurz"])
        #expect(PlannedTourFilter(ascent: ValueLimits(upper: 100)).hasFilters)
        var filter = PlannedTourFilter(text: "u", distance: ValueLimits(lower: 1), kind: .car)
        filter.reset()
        #expect(filter == PlannedTourFilter(text: "u"))
    }

    @Test("Tours split by sport, and car and motorcycle can be picked among the vehicles")
    func kinds() {
        var car = Self.summary("Passfahrt", km: 80)
        car.kind = .car
        var motorcycle = Self.summary("Kurvenrunde", km: 120)
        motorcycle.kind = .motorcycle
        let tours = [Self.summary("Bäckerrunde", km: 8), car, motorcycle]
        #expect(tours.tours(of: .cycling).map(\.name) == ["Bäckerrunde"])
        #expect(tours.tours(of: .vehicle).map(\.name) == ["Passfahrt", "Kurvenrunde"])
        #expect(tours.tours(of: .running).isEmpty)
        #expect(PlannedTourFilter(kind: .motorcycle).apply(tours).map(\.name) == ["Kurvenrunde"])
        #expect(PlannedTourFilter(kind: .car).resolved(sport: .cycling).apply(tours.tours(of: .cycling)).count == 1)
        #expect(PlannedTourFilter(kind: .car).resolved(sport: .vehicle).kind == .car)
        #expect(PlannedTour.kinds == [.bike, .car, .motorcycle])
        #expect(PlannedTour.kind(rawValue: nil) == .bike)
        #expect(PlannedTour.kind(rawValue: "hovercraft") == .bike)
        #expect(PlannedTour.kind(rawValue: "car") == .car)
    }

    @Test("A slider runs from 0 to the largest value, in steps that suit it; the ends set no limit")
    func scale() {
        let tours = [Self.summary("Kurz", km: 8.2), Self.summary("Lang", km: 87)]
        let distance = SliderScale.distance(tours)
        #expect(distance.step == 5_000)
        #expect(distance.maximum == 90_000)
        #expect(distance.limits(low: 0, high: 90_000) == ValueLimits())
        #expect(distance.limits(low: 11_000, high: 52_000) == ValueLimits(lower: 10_000, upper: 50_000))
        #expect(distance.limits(low: 60_000, high: 20_000) == ValueLimits(lower: 60_000, upper: 60_000))
        #expect(distance.positions(of: ValueLimits()) == (0, 90_000))
        // Limits from a longer list stand at the ends of a shorter scale.
        #expect(distance.positions(of: ValueLimits(lower: 200_000, upper: 300_000)) == (90_000, 90_000))
        #expect(SliderScale.distance([Self.summary("Nah", km: 30)]).step == 1_000)
        #expect(SliderScale.ascent(tours) == SliderScale.ascent([tours[0]]))
        #expect(SliderScale.ascent(tours).step == 10)
        #expect(SliderScale.ascent([PlannedTourSummary]()).maximum == 10)
    }

    @Test("The preview keeps at most the asked number of points, first and last among them")
    func thinned() {
        let points = Self.line(1000)
        let preview = PlannedTour.thinned(points, to: PlannedTour.previewPointCount)
        #expect(preview.count == PlannedTour.previewPointCount)
        #expect(preview.first == points.first)
        #expect(preview.last == points.last)
        #expect(PlannedTour.thinned(Array(points.prefix(10)), to: 64).count == 10)
    }

    @Test("The profile runs from 0 to the whole distance and skips points without height")
    func profile() throws {
        let points = Self.line(1000, ele: { $0 % 10 == 5 ? nil : 300 + Double($0) / 10 })
        let profile = PlannedTour.profile(of: points, count: 100)
        #expect(profile.count <= 101 && profile.count >= 90)
        #expect(profile.first?.distance == 0)
        let last = try #require(profile.last)
        #expect(abs(last.distance - 999 * 50) < 1)
        #expect(zip(profile, profile.dropFirst()).allSatisfy { $0.distance < $1.distance })
        #expect(PlannedTour.altitudeRange(of: points) == 300...399.9)
    }

    @Test("Without heights there is no profile and no range")
    func noHeights() {
        let points = Self.line(50, ele: { _ in nil })
        #expect(PlannedTour.profile(of: points).isEmpty)
        #expect(PlannedTour.altitudeRange(of: points) == nil)
        #expect(PlannedTour.profile(of: Self.line(30)).count == 30)
    }

    @Test("A trashed tour counts down the days left")
    func daysLeft() {
        let deleted = Date(timeIntervalSince1970: 1_800_000_000)
        let trashed = TrashedPlannedTour(tour: Self.summary("Alt", km: 10), deletedAt: deleted)
        #expect(trashed.daysLeft(now: deleted) == 30)
        #expect(trashed.daysLeft(now: deleted.addingTimeInterval(29.5 * 86_400)) == 1)
        #expect(trashed.daysLeft(now: deleted.addingTimeInterval(40 * 86_400)) == 0)
    }
}
