import Foundation

/// Search and filters of a ride list (B-222, LIST-05): the name, the bike, a period, and length
/// and ascent from … to (B-401). One rule for the iPhone and, with B-244, the Mac, so both find the same rides.
public struct RideFilter: Sendable, Equatable, Hashable {
    /// Part of the name; empty finds every ride. Case and accents do not matter.
    public var text: String
    public var bike: BikeFilter
    public var period: RidePeriod
    /// Metres.
    public var distance: ValueLimits
    /// Metres up; with a limit, rides without an ascent do not pass.
    public var ascent: ValueLimits
    /// Bosch FIT or GPX (B-337, the iPhone and iPad); the Mac keeps its own source filter.
    public var source: SourceFilter

    public init(text: String = "", bike: BikeFilter = .all, period: RidePeriod = .all,
                distance: ValueLimits = ValueLimits(), ascent: ValueLimits = ValueLimits(), source: SourceFilter = .all) {
        self.text = text
        self.bike = bike
        self.period = period
        self.distance = distance
        self.ascent = ascent
        self.source = source
    }

    /// Whether any filter or search narrows the list.
    public var isActive: Bool { !trimmedText.isEmpty || hasFilters }

    /// Whether a filter other than the search is set; the filter button shows it filled.
    public var hasFilters: Bool {
        bike.isActive || period != .all || distance.isSet || ascent.isSet || source.isActive
    }

    private var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Whether a ride with these values passes. `distance` and `ascent` in metres.
    public func admits(name: String, startDate: Date, bikeID: UUID?, distance metres: Double, ascent metresUp: Int?,
                       now: Date = .now, calendar: Calendar = .current) -> Bool {
        let search = trimmedText
        if !search.isEmpty, !name.localizedStandardContains(search) { return false }
        guard bike.admits(bikeID: bikeID) else { return false }
        guard period.contains(startDate, now: now, calendar: calendar) else { return false }
        return distance.contains(metres) && ascent.contains(optional: metresUp)
    }

    public func admits(_ ride: RideExchange.Ride, now: Date = .now, calendar: Calendar = .current) -> Bool {
        source.admits(source: RideSource(rawValue: ride.source))
            && admits(name: ride.name, startDate: ride.startDate, bikeID: ride.bikeID, distance: ride.distance,
                      ascent: ride.totalAscent, now: now, calendar: calendar)
    }

    /// The same filter, with a bike that is gone or a bike filter without a second bike as “all”
    /// (`BikeFilter.resolved`), and without a source filter when there is no GPX ride
    /// (`SourceFilter.resolved`), so a hidden choice does not keep working unseen.
    public func resolved(knownBikeIDs: Set<UUID>, hasGPXRides: Bool = true) -> RideFilter {
        var filter = self
        filter.bike = bike.resolved(knownBikeIDs: knownBikeIDs)
        filter.source = source.resolved(hasGPXRides: hasGPXRides)
        return filter
    }
}

extension RideExchange.Library {
    /// The rides that pass the filter, by month as in `months()`.
    public func months(filteredBy filter: RideFilter, now: Date = .now, calendar: Calendar = .current) -> [Month] {
        guard filter.isActive else { return months(calendar: calendar) }
        var library = self
        library.rides = rides.filter { filter.admits($0, now: now, calendar: calendar) }
        return library.months(calendar: calendar)
    }
}
