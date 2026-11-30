import Foundation
import SwiftData
import Testing
@testable import WattspurKit
@testable import WattspurCore

/// The sport switch (B-288, B-289): which sports there are, which one is shown, and what counts
/// in its totals. All rides here are made up.
@MainActor
@Suite("Sport choice")
struct SportChoiceTests {
    let container: ModelContainer
    var context: ModelContext { container.mainContext }

    init() throws {
        container = try ModelContainer(for: Schema(WattspurSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func bike(_ name: String, _ kind: BikeKind, archived: Bool = false) -> Bike {
        let bike = Bike(name: name)
        bike.kind = kind
        bike.isArchived = archived
        context.insert(bike)
        return bike
    }

    private func ride(on bike: Bike?, kind: BikeKind? = nil) -> Ride {
        let ride = Ride(name: "Tour", startDate: Date(timeIntervalSince1970: 1_800_000_000))
        ride.distance = 10_000
        context.insert(ride)
        ride.bike = bike
        ride.sportRawValue = kind?.rawValue
        return ride
    }

    @Test("Only cycling: no switch; a new library is cycling too")
    func onlyCycling() {
        #expect(SportChoice.available(deviceKinds: [String](), rideSports: [Sport]()) == [.cycling])
        let sports = SportChoice.available(deviceKinds: ["bike", "gravel"], rideSports: [.cycling])
        #expect(sports == [.cycling])
        #expect(!SportChoice.showsSwitch(available: sports))
    }

    @Test("A device or a ride of a second sport brings the switch, in a fixed order")
    func secondSport() {
        #expect(SportChoice.available(deviceKinds: ["car", "bike"], rideSports: [Sport]()) == [.cycling, .vehicle])
        #expect(SportChoice.available(deviceKinds: ["bike"], rideSports: [.vehicle]) == [.cycling, .vehicle])
        #expect(SportChoice.available(deviceKinds: ["runningShoe", "motorcycle"], rideSports: [.cycling]) == [.cycling, .vehicle, .running])
        #expect(SportChoice.showsSwitch(available: [.cycling, .vehicle]))
        // Unknown raw values from newer versions count as a bicycle.
        #expect(SportChoice.available(deviceKinds: ["hovercraft"], rideSports: [Sport]()) == [.cycling])
    }

    @Test("The stored sport wins while it is there, else the first sport there is")
    func resolved() {
        #expect(SportChoice.resolved(.vehicle, available: [.cycling, .vehicle]) == .vehicle)
        #expect(SportChoice.resolved(.running, available: [.cycling, .vehicle]) == .cycling)
        #expect(SportChoice.resolved(nil, available: [.cycling, .vehicle]) == .cycling)
        // Only car rides: the car is shown, not an empty cycling area.
        #expect(SportChoice.resolved(.cycling, available: [.vehicle]) == .vehicle)
    }

    @Test("Archived devices and rides in the trash or the sample bring no sport")
    func libraryAvailable() {
        let nadja = bike("Nadja", .bike)
        let old = bike("Old car", .car, archived: true)
        _ = ride(on: nadja)
        let trashed = ride(on: nil, kind: .motorcycle)
        trashed.deletedAt = .now
        #expect(SportChoice.available(bikes: [nadja, old], rides: [trashed]) == [.cycling])
        let car = ride(on: old)
        #expect(SportChoice.available(bikes: [nadja, old], rides: [car]) == [.cycling, .vehicle])
        let hired = ride(on: nil, kind: .car)
        #expect(SportChoice.available(bikes: [nadja], rides: [hired]) == [.cycling, .vehicle])
    }

    @Test("Each sport counts only its own rides, also without a device")
    func totals() {
        let nadja = bike("Nadja", .bike)
        let nugget = bike("Nugget", .car)
        let onBike = ride(on: nadja)
        let inCar = ride(on: nugget)
        let rentalCar = ride(on: nil, kind: .car)
        let hiredBike = ride(on: nil, kind: .bike)
        #expect(onBike.countsInTotals(sport: .cycling) && hiredBike.countsInTotals(sport: .cycling))
        #expect(!inCar.countsInTotals(sport: .cycling) && !rentalCar.countsInTotals(sport: .cycling))
        #expect(inCar.countsInTotals(sport: .vehicle) && rentalCar.countsInTotals(sport: .vehicle))
        #expect(!onBike.countsInTotals(sport: .vehicle))
        #expect(inCar.countsInTotals(sport: .vehicle, bikeFilter: .bike(nugget.id)))
        #expect(!rentalCar.countsInTotals(sport: .vehicle, bikeFilter: .bike(nugget.id)))
        onBike.deletedAt = .now
        #expect(!onBike.countsInTotals(sport: .cycling))
    }

    @Test("The device filter keeps only devices of the shown sport")
    func filterWithinSport() {
        let nadja = bike("Nadja", .bike)
        let cube = bike("Cube", .mountain)
        let nugget = bike("Nugget", .car)
        let bikes = [nadja, cube, nugget]
        #expect(BikeFilter.bike(nadja.id).resolved(sport: .cycling, bikes: bikes) == .bike(nadja.id))
        // A car chosen while cycling is shown: all bikes.
        #expect(BikeFilter.bike(nugget.id).resolved(sport: .cycling, bikes: bikes) == .all)
        // Only one vehicle: nothing to filter.
        #expect(BikeFilter.bike(nugget.id).resolved(sport: .vehicle, bikes: bikes) == .all)
        let bulli = bike("Bulli", .car, archived: true)
        #expect(BikeFilter.bike(bulli.id).resolved(sport: .vehicle, bikes: bikes + [bulli]) == .bike(bulli.id))
    }

    @Test("The map shows only the sport; rides picked by hand stay")
    func map() {
        let nugget = bike("Nugget", .car)
        let onBike = ride(on: nil)
        let inCar = ride(on: nugget)
        #expect(onBike.isOnMap(MapFilter(sport: .cycling)) && !inCar.isOnMap(MapFilter(sport: .cycling)))
        #expect(inCar.isOnMap(MapFilter(sport: .vehicle)) && !onBike.isOnMap(MapFilter(sport: .vehicle)))
        #expect(onBike.isOnMap(MapFilter()) && inCar.isOnMap(MapFilter()))
        #expect(inCar.isOnMap(MapFilter(selectedIDs: [inCar.id], sport: .cycling)))
    }

    @Test("Each sport keeps its own records: no power or streak for a car")
    func records() {
        let day = 86_400.0
        func figures(_ sport: Sport, days: Double, km: Double, power: Int?) -> HighlightRide {
            HighlightRide(figures: RideFigures(startDate: Date(timeIntervalSince1970: 1_800_000_000 + days * day), distance: km * 1000,
                                               timerTime: 3600, averageSpeed: km / 3.6, averagePower: power,
                                               maxSpeed: km / 2, maxPower: power, sport: sport),
                          timeZone: TimeZone(identifier: "Europe/Berlin")!)
        }
        let cars = [figures(.vehicle, days: 0, km: 80, power: 300), figures(.vehicle, days: 1, km: 120, power: nil)]
        let kinds = Set(RideRecords.records(cars).map(\.kind))
        #expect(kinds == [.longestDistance, .longestDuration, .highestAverageSpeed, .highestSpeed])
        #expect(RideRecords.records(cars).first { $0.kind == .longestDistance }?.rideIDs == [cars[1].id])
        let bikes = [figures(.cycling, days: 0, km: 30, power: 180), figures(.cycling, days: 1, km: 40, power: 200)]
        let bikeKinds = Set(RideRecords.records(bikes).map(\.kind))
        #expect(bikeKinds.isSuperset(of: [.highestAveragePower, .highestPower, .longestStreak]))
        // Mixed in by mistake, a car never takes a cycling record.
        let mixed = RideRecords.records(bikes + cars)
        #expect(mixed.first { $0.kind == .highestAveragePower }?.rideIDs == [bikes[1].id])
        #expect(mixed.first { $0.kind == .longestStreak }?.rideIDs == bikes.map(\.id))
        #expect(!RecordKind.highestPower.applies(to: .vehicle) && RecordKind.highestSpeed.applies(to: .vehicle))
        #expect(RecordKind.longestStreak.applies(to: .running) && !RecordKind.highestSpeed.applies(to: .running))
    }

    @Test("iPhone: the library of one sport, its devices and its tiles")
    func phoneLibrary() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let cube = RideExchange.Bike(id: UUID(), name: "Cube", kind: "bike", color: "blue", isEbike: true, isArchived: false)
        let nugget = RideExchange.Bike(id: UUID(), name: "Nugget", kind: "car", color: "teal", isEbike: false, isArchived: false)
        func ride(_ bike: RideExchange.Bike?, kind: String? = nil, km: Double) -> RideExchange.Ride {
            RideExchange.Ride(id: UUID(), name: "Tour", startDate: now.addingTimeInterval(-3600), bikeID: bike?.id, kind: kind,
                              source: "gpx", timerTime: 3600, elapsedTime: 3600, distance: km * 1000)
        }
        let library = RideExchange.Library(generatedAt: now, generator: "test", bikes: [cube, nugget],
                                           rides: [ride(cube, km: 20), ride(nugget, km: 100), ride(nil, kind: "motorcycle", km: 50)])
        #expect(library.availableSports() == [.cycling, .vehicle])
        #expect(library.only(.vehicle).rides.count == 2 && library.only(.cycling).rides.count == 1)
        #expect(library.devices(of: .vehicle).map(\.name) == ["Nugget"])
        #expect(library.totals(of: .vehicle, now: now).weekDistance == 150_000)
        #expect(library.totals(of: .cycling, now: now).weekDistance == 20_000)
        let onlyBikes = RideExchange.Library(generatedAt: now, generator: "test", bikes: [cube], rides: [])
        #expect(!SportChoice.showsSwitch(available: onlyBikes.availableSports()))
    }
}
