import Foundation
import Testing
@testable import WattspurCore

@Suite("Search and filters of the ride list (B-222)")
struct RideFilterTests {
    static let cube = UUID()
    static let cargo = UUID()
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        calendar.firstWeekday = 2
        return calendar
    }()
    /// Thursday 5 Nov 2026, noon.
    static let now = Date(timeIntervalSince1970: 1_793_876_400)

    static func ride(_ name: String, daysAgo: Double, km: Double, bike: UUID? = cube, source: String = "fit",
                     up: Int? = nil) -> RideExchange.Ride {
        RideExchange.Ride(id: UUID(), name: name, startDate: now.addingTimeInterval(-daysAgo * 86_400), bikeID: bike,
                          source: source, timerTime: 3600, elapsedTime: 3600, distance: km * 1000, totalAscent: up)
    }

    static let rides = [
        ride("Zur Arbeit", daysAgo: 0, km: 14.8, up: 90),
        ride("Feierabendrunde", daysAgo: 2, km: 32.1, bike: cargo, up: 420),
        ride("Runde am Mittag", daysAgo: 40, km: 10.0),
        ride("Ausflug Odenwald", daysAgo: 400, km: 61.5, up: 980),
        ride("Brötchen holen", daysAgo: 1, km: 2.4, source: "gpx"),
    ]

    private func names(_ filter: RideFilter) -> [String] {
        Self.rides.filter { filter.admits($0, now: Self.now, calendar: Self.calendar) }.map(\.name)
    }

    @Test("The source filter on the iPhone and iPad: Bosch FIT or GPX; hidden without a GPX ride (B-337)")
    func source() {
        #expect(names(RideFilter(source: .gpx)) == ["Brötchen holen"])
        #expect(names(RideFilter(source: .fit)).count == Self.rides.count - 1)
        #expect(RideFilter(source: .gpx).isActive && RideFilter(source: .gpx).hasFilters)
        #expect(RideFilter(source: .gpx).resolved(knownBikeIDs: [], hasGPXRides: false).source == .all)
        #expect(RideFilter(source: .gpx).resolved(knownBikeIDs: []).source == .gpx)
    }

    @Test("Without search or filter every ride passes")
    func nothingSet() {
        let filter = RideFilter()
        #expect(!filter.isActive)
        #expect(names(filter).count == Self.rides.count)
    }

    @Test("The search finds part of the name, without case and accents; blanks alone do not filter")
    func search() {
        #expect(names(RideFilter(text: "runde")) == ["Feierabendrunde", "Runde am Mittag"])
        #expect(names(RideFilter(text: "brotchen")) == ["Brötchen holen"])
        #expect(names(RideFilter(text: "  ")).count == Self.rides.count)
        #expect(!RideFilter(text: "  ").isActive)
        #expect(RideFilter(text: "x").isActive && !RideFilter(text: "x").hasFilters)
    }

    @Test("Bike, period and distance narrow the list together")
    func combined() {
        #expect(names(RideFilter(bike: .bike(Self.cargo))) == ["Feierabendrunde"])
        #expect(names(RideFilter(period: .thisWeek)) == ["Zur Arbeit", "Feierabendrunde", "Brötchen holen"])
        #expect(names(RideFilter(period: .thisWeek, distance: ValueLimits(lower: 10_000, upper: 25_000))) == ["Zur Arbeit"])
        #expect(names(RideFilter(text: "runde", bike: .bike(Self.cube))) == ["Runde am Mittag"])
        #expect(RideFilter(distance: ValueLimits(lower: 50_000)).hasFilters)
    }

    @Test("Length and ascent from … to, both ends included; an ascent limit hides rides without one (B-401)")
    func limits() {
        #expect(names(RideFilter(distance: ValueLimits(lower: 50_000))) == ["Ausflug Odenwald"])
        #expect(names(RideFilter(distance: ValueLimits(lower: 10_000, upper: 14_800))) == ["Zur Arbeit", "Runde am Mittag"])
        #expect(names(RideFilter(ascent: ValueLimits(upper: 420))) == ["Zur Arbeit", "Feierabendrunde"])
        #expect(names(RideFilter(ascent: ValueLimits(lower: 500))) == ["Ausflug Odenwald"])
        #expect(RideFilter(ascent: ValueLimits(upper: 420)).isActive)
    }

    @Test("The Mac keeps the limits as text")
    func rawLimits() {
        for limits in [ValueLimits(), ValueLimits(lower: 10_000), ValueLimits(upper: 500),
                       ValueLimits(lower: 1_000, upper: 2_000)] {
            #expect(ValueLimits(rawValue: limits.rawValue) == limits)
        }
        #expect(ValueLimits(rawValue: "") == nil)
        #expect(ValueLimits(rawValue: "a:b") == nil)
    }

    @Test("A bike filter without a second bike, or for a bike that is gone, counts as all")
    func resolved() {
        let filter = RideFilter(bike: .bike(Self.cargo))
        #expect(filter.resolved(knownBikeIDs: [Self.cube, Self.cargo]).bike == .bike(Self.cargo))
        #expect(filter.resolved(knownBikeIDs: [Self.cargo]).bike == .all)
        #expect(filter.resolved(knownBikeIDs: [Self.cube, UUID()]).bike == .all)
    }

    @Test("The months hold only the rides that pass")
    func months() {
        let library = RideExchange.Library(generatedAt: Self.now, generator: "test", bikes: [], rides: Self.rides)
        let months = library.months(filteredBy: RideFilter(distance: ValueLimits(upper: 9_000)), now: Self.now,
                                    calendar: Self.calendar)
        #expect(months.flatMap(\.rides).map(\.name) == ["Brötchen holen"])
        #expect(library.months(filteredBy: RideFilter(), now: Self.now, calendar: Self.calendar).flatMap(\.rides).count == 5)
    }
}
