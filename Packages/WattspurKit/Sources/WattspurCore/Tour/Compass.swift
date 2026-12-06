import Foundation

/// The eight directions of the compass rose, for the way back to a tour (B-378): the Live Activity
/// and the screen name the direction when they cannot turn an arrow to the course of the ride.
public enum Compass: Int, Codable, Sendable, CaseIterable {
    case north, northEast, east, southEast, south, southWest, west, northWest

    /// The direction nearest to a bearing in degrees clockwise from north, any value.
    public init(bearing: Double) {
        let turns = ((bearing / 45).rounded().truncatingRemainder(dividingBy: 8) + 8).truncatingRemainder(dividingBy: 8)
        self = Compass(rawValue: Int(turns)) ?? .north
    }
}
