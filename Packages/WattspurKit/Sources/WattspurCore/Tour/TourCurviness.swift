import Foundation

/// How curvy a planned tour is (B-419), with the method and the words of a ride
/// (`CurvatureAnalyzer`, `Curviness`).
///
/// A planned line has no times and its points lie far apart, 37 m on average in komoot, more than
/// 100 m in places. The analyzer takes such a step for a gap, so the line is filled in first and
/// given even times.
public enum TourCurviness {
    /// Metres between the points handed to the analyzer at most.
    static let step = 20.0
    /// A leg longer than this is no way drawn between two points, such as a ferry or a second track
    /// of the file; it is left as a gap.
    static let maximumLeg = 5000.0

    /// Curvature per kilometre; `nil` with less than a kilometre that counts.
    public static func perKm(of points: [PlannedTour.Point]) -> Double? {
        var samples: [RideSample] = []
        func add(_ latitude: Double, _ longitude: Double) {
            samples.append(RideSample(time: Double(samples.count), latitude: latitude, longitude: longitude))
        }
        let line = points.filter { abs($0.latitude) <= 90 && abs($0.longitude) <= 180 }
        for point in line.prefix(1) { add(point.latitude, point.longitude) }
        for (a, b) in zip(line, line.dropFirst()) {
            let metres = GPXGeo.distance(a.latitude, a.longitude, b.latitude, b.longitude)
            guard metres.isFinite else { continue }
            let parts = metres <= maximumLeg ? max(1, Int((metres / step).rounded(.up))) : 1
            for part in 1...parts {
                let share = Double(part) / Double(parts)
                add(a.latitude + (b.latitude - a.latitude) * share, a.longitude + (b.longitude - a.longitude) * share)
            }
        }
        return CurvatureAnalyzer.analyze(samples).perKm
    }
}
