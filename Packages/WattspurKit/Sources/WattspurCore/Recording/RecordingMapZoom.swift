import Foundation

/// How far the recording map is zoomed out (B-363). A fresh `MKMapView` starts with a view of whole
/// continents. When the recording is resumed after a crash, the first fix can come before MapKit's
/// follow mode zooms in; the map then kept that view for the rest of the ride. A distance far beyond
/// any ride counts as "not chosen by the rider" and goes back to the standard zoom around the position.
public enum RecordingMapZoom {
    /// The zoom of a new recording map, in metres from the ground.
    public static let standardDistance = 1_500.0
    /// More than this shows a whole region, not a ride (about 300 km from the ground).
    public static let maximumDistance = 300_000.0

    /// In 3D the camera comes this much closer than in 2D: the “medium distance” of the design (B-377).
    public static let tiltedShare = 0.5
    /// From farther away MapKit tilts less than asked: in the simulator 60° up to about 1,200 m, 35° at
    /// 1,500 m (B-377).
    public static let maximumTiltedDistance = 1_000.0

    /// The camera's distance for the rider's zoom, which counts in 2D metres.
    public static func cameraDistance(rider: Double, tilted: Bool) -> Double {
        tilted ? min(distance(rider) * tiltedShare, maximumTiltedDistance) : distance(rider)
    }

    /// The closest zoom a gesture gives, in 2D metres.
    public static let minimumDistance = 100.0

    /// The rider's zoom after zooming by `scale` (2 shows everything twice as large) from `start`,
    /// while the app sets the camera itself. In 3D no farther than the camera goes there, so every
    /// pinch back in is seen at once.
    public static func zoomed(_ start: Double, by scale: Double, tilted: Bool) -> Double {
        guard scale.isFinite, scale > 0 else { return distance(start) }
        let farthest = tilted ? maximumTiltedDistance / tiltedShare : maximumDistance
        let from = min(distance(start), farthest)
        return min(max(from / scale, minimumDistance), farthest)
    }

    /// Whether the map shows far more than a ride, or its distance is not known.
    public static func showsTooMuch(_ distance: Double) -> Bool {
        !(distance.isFinite && distance > 0 && distance <= maximumDistance)
    }

    /// The distance to keep while the map turns: the rider's zoom, or the standard one.
    public static func distance(_ current: Double) -> Double {
        showsTooMuch(current) ? standardDistance : current
    }
}
