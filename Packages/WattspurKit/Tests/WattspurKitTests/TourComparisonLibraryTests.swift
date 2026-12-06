import Foundation
import SwiftData
import Testing
@testable import WattspurKit
@testable import WattspurCore

/// The ride and tour of the page “planned vs. ridden” read from the library (B-409). Invented
/// files only: a tour 450 m north, and a ride along it with a side step of 200 m in the middle.
private struct ImportFailure: Error {}

@MainActor
@Suite("Tour comparison in the library")
final class TourComparisonLibraryTests {
    let container: ModelContainer
    let library: RideLibrary

    init() throws {
        container = try ModelContainer(for: Schema(WattspurSchema.models),
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        library = RideLibrary(context: container.mainContext, importers: [FITRideImporter(), GPXRideImporter()])
        _ = library.prepareBikes()
    }

    private static func tour() -> Data {
        let body = (0..<20).map { "<trkpt lat=\"\(50 + Double($0) * 50 / 110_540)\" lon=\"9.0\"><ele>\(300 + $0)</ele></trkpt>" }.joined()
        return Data("""
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="Planer" xmlns="http://www.topografix.com/GPX/1/1"><trk><name>Waldschleife</name><trkseg>\(body)</trkseg></trk></gpx>
        """.utf8)
    }

    /// 20 points 50 m apart with 1 s steps; between 400 m and 600 m 80 m to the east.
    private static func ride() -> Data {
        let start = Date(timeIntervalSince1970: 1_780_732_800)
        let body = (0..<20).map { i in
            let east = (8...11).contains(i) ? 80.0 / (111_320 * cos(50 * Double.pi / 180)) : 0
            return "<trkpt lat=\"\(50 + Double(i) * 50 / 110_540)\" lon=\"\(9.0 + east)\"><ele>\(300 + i)</ele><time>\(GPXWriter.timestamp(start.addingTimeInterval(Double(i) * 10)))</time></trkpt>"
        }.joined()
        return Data("""
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="Wattspur" xmlns="http://www.topografix.com/GPX/1/1"><trk><name>Sonntagsrunde</name><trkseg>\(body)</trkseg></trk></gpx>
        """.utf8)
    }

    private func importBoth() throws -> (tour: UUID, ride: Ride) {
        let tourID = try #require(library.importFile(data: Self.tour(), fileName: "Wald.gpx", as: .plannedTour).outcome.plannedRouteID)
        guard case .imported(let rideID) = library.importFile(data: Self.ride(), fileName: "Runde.gpx", as: .ride).outcome else {
            throw ImportFailure()
        }
        return (tourID, try #require(library.ride(withID: rideID)))
    }

    @Test("A linked ride gives the input for the comparison, and the comparison finds the side step")
    func linked() throws {
        let (tourID, ride) = try importBoth()
        #expect(library.tourComparisonInput(rideID: ride.id) == nil)
        library.link(ride, toPlannedRoute: tourID)
        let input = try #require(library.tourComparisonInput(rideID: ride.id))
        #expect(input.rideName == ride.name)
        #expect(input.tourName == "Waldschleife")
        #expect(input.tourPoints.count == 20)
        let result = try #require(input.compare())
        #expect(result.deviations.count == 1)
        #expect(result.onTourShare > 0.5 && result.onTourShare < 0.9)
    }

    @Test("A ride in the trash or a tour in the trash gives no input")
    func trash() throws {
        let (tourID, ride) = try importBoth()
        library.link(ride, toPlannedRoute: tourID)
        #expect(library.rides(following: tourID).map(\.id) == [ride.id])
        library.moveToTrash([try #require(library.plannedRoute(withID: tourID))])
        #expect(library.tourComparisonInput(rideID: ride.id) == nil)
        library.restore([try #require(library.plannedRoute(withID: tourID))])
        #expect(library.tourComparisonInput(rideID: ride.id) != nil)
        library.moveToTrash(ride)
        #expect(library.tourComparisonInput(rideID: ride.id) == nil)
        #expect(library.rides(following: tourID).isEmpty)
    }
}
