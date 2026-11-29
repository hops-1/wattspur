import AppKit
import CoreLocation
import Observation
import WattspurKit

/// The spot on a planned tour that the elevation profile and the map show together (B-392), like
/// `RideCursor` on a ride: the one under the pointer, or the one held with a click.
@MainActor
@Observable
final class TourCursor: MapCursor {
    private(set) var track = PlannedTourTrack(points: [])
    private(set) var hover: PlannedTourTrack.Spot?
    private(set) var held: PlannedTourTrack.Spot?

    /// What profile and map show: the held spot, else the one under the pointer.
    var current: PlannedTourTrack.Spot? { held ?? hover }
    var isHeld: Bool { held != nil }

    var mapCoordinate: CLLocationCoordinate2D? {
        current.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    var canToggleHold: Bool { isHeld || hover != nil }

    /// A new tour: forget the old spot.
    func reset(track: PlannedTourTrack) {
        self.track = track
        hover = nil
        held = nil
    }

    /// The pointer is over the profile at `km` kilometres from the start.
    func hover(atKm km: Double) {
        let spot = track.spot(atDistance: km * 1000)
        if spot != hover { hover = spot }
    }

    /// The pointer is over the map at a position, `metres` being how close it has to be to the line.
    func hover(latitude: Double, longitude: Double, within metres: Double) {
        let found = track.spot(nearestToLatitude: latitude, longitude: longitude)
        let spot = found.flatMap { $0.metres <= metres ? $0.spot : nil }
        if spot != hover { hover = spot }
    }

    func endHover() {
        if hover != nil { hover = nil }
    }

    /// A click: holds the spot under the pointer, or lets go of the held one.
    func toggleHold() {
        if held != nil {
            release()
        } else if let hover {
            held = hover
            announce(String(localized: "Position held at \(TourSpotText.line(hover))"))
        }
    }

    func release() {
        guard held != nil else { return }
        held = nil
        announce(String(localized: "Position released"))
    }

    private func announce(_ text: String) {
        NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                             userInfo: [.announcement: text, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }
}
