import MapKit

/// The view of the map “planned vs. ridden” (B-409): the tour and the ride both in view, with some
/// room around them. The apps draw the lines themselves (SwiftUI is not allowed in this package).
public enum TourComparisonFraming {
    /// The smallest rectangle around the points, widened by 15 % and at least 400 m each way;
    /// the whole world for no points.
    public static func rect(of lines: [[CLLocationCoordinate2D]]) -> MKMapRect {
        var rect = MKMapRect.null
        for point in lines.joined() {
            let mapPoint = MKMapPoint(point)
            rect = rect.union(MKMapRect(x: mapPoint.x, y: mapPoint.y, width: 0, height: 0))
        }
        guard !rect.isNull else { return .world }
        // Metres to map points differ with the latitude; 400 m is about 400 × this many points.
        let perMetre = MKMapPointsPerMeterAtLatitude(MKMapPoint(x: rect.midX, y: rect.midY).coordinate.latitude)
        return rect.insetBy(dx: -max(rect.width * 0.15, 400 * perMetre), dy: -max(rect.height * 0.15, 400 * perMetre))
    }
}
