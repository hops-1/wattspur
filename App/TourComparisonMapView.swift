import MapKit
import SwiftUI
import WattspurCore
import WattspurMap

/// The map of “planned vs. ridden” (B-409): the tour wide and calm underneath, the ride over it, the
/// stretches where the ride left the tour on top. Apple's map; the iPhone draws the same
/// (`iOS/PhoneComparisonMap.swift`), because `Shared/` has no MapKit.
struct TourComparisonMapView: View {
    let tour: [PlannedTour.Point]
    let ride: [[RoutePoint]]
    let deviations: [[RoutePoint]]
    @Environment(\.colorScheme) private var scheme

    private func coordinates(_ points: [RoutePoint]) -> [CLLocationCoordinate2D] {
        points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    var body: some View {
        let tourLine = tour.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
        let rideLines = ride.map(coordinates)
        Map(initialPosition: .rect(TourComparisonFraming.rect(of: [tourLine] + rideLines))) {
            MapPolyline(coordinates: tourLine)
                .stroke(PlannedTourColor.line(scheme).opacity(0.55), style: StrokeStyle(lineWidth: 9, lineCap: .round, lineJoin: .round))
            ForEach(Array(rideLines.enumerated()), id: \.offset) { _, part in
                MapPolyline(coordinates: part)
                    .stroke(scheme == .dark ? Color(red: 1, green: 0.31, blue: 0.63) : Color(red: 0.76, green: 0.09, blue: 0.49),
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            }
            ForEach(Array(deviations.map(coordinates).enumerated()), id: \.offset) { _, part in
                MapPolyline(coordinates: part)
                    .stroke(scheme == .dark ? Color(red: 1, green: 0.63, blue: 0.25) : Color(red: 0.71, green: 0.33, blue: 0),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
    }
}
