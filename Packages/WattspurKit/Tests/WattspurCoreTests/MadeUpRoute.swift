import Foundation
@testable import WattspurCore

/// Invented lines for the navigation tests (B-375), described in metres east and north of an
/// invented place.
enum MadeUpRoute {
    struct Spot: Equatable {
        var east: Double
        var north: Double

        init(_ east: Double, _ north: Double) {
            self.east = east
            self.north = north
        }

        var point: PlannedTour.Point {
            PlannedTour.Point(latitude: 50 + north / 111_195, longitude: 9 + east / (111_195 * cos(50 * .pi / 180)))
        }
    }

    static func points(_ spots: [Spot]) -> [PlannedTour.Point] { spots.map(\.point) }

    /// Places every `step` metres along the line through the corners, the corners included.
    static func along(_ corners: [Spot], every step: Double = 10) -> [Spot] {
        var result = Array(corners.prefix(1))
        for (a, b) in zip(corners, corners.dropFirst()) {
            let length = hypot(b.east - a.east, b.north - a.north)
            let count = max(1, Int((length / step).rounded(.up)))
            for index in 1...count {
                let share = Double(index) / Double(count)
                result.append(Spot(a.east + (b.east - a.east) * share, a.north + (b.north - a.north) * share))
            }
        }
        return result
    }

    /// A line from the start heading north: each leg is its length, then the turn behind it in
    /// degrees, positive to the right.
    static func legs(_ legs: [(metres: Double, turn: Double)], last: Double) -> [Spot] {
        var result = [Spot(0, 0)]
        var heading = 0.0
        for leg in legs + [(last, 0)] {
            let from = result[result.count - 1]
            result.append(Spot(from.east + leg.metres * sin(heading * .pi / 180),
                               from.north + leg.metres * cos(heading * .pi / 180)))
            heading += leg.turn
        }
        return result
    }

    /// The same places moved a little to alternating sides, like a restless GPS.
    static func noisy(_ spots: [Spot], by metres: Double) -> [Spot] {
        spots.enumerated().map { index, spot in
            Spot(spot.east + metres * (index % 2 == 0 ? 1 : -1), spot.north + metres * (index % 3 == 0 ? 1 : -1) / 2)
        }
    }
}

extension RouteProgress {
    init(corners: [MadeUpRoute.Spot]) { self.init(points: MadeUpRoute.points(corners)) }

    mutating func update(_ spot: MadeUpRoute.Spot) {
        update(latitude: spot.point.latitude, longitude: spot.point.longitude)
    }

    /// Rides through the places and returns the progress after each of them.
    @discardableResult
    mutating func ride(_ spots: [MadeUpRoute.Spot]) -> [RouteProgress] {
        spots.map { spot in
            update(spot)
            return self
        }
    }
}
