import Foundation

/// How the recording map looks at the ride (B-280, B-377): north up and flat as MapKit follows the
/// position, or the direction of travel up, flat or tilted. With the direction of travel up the own
/// position sits in the lower third, in 2D and in 3D, so it stays put when the rider switches.
public struct RecordingPerspective: Equatable, Sendable {
    /// The camera's tilt in 3D, in degrees from straight down.
    public static let tilt = 60.0
    /// Where the own position sits while the direction of travel is up, as a share of the free height
    /// of the map from the top (design B-374, “Karte B”).
    public static let positionShare = 0.72

    public private(set) var headingUp: Bool
    /// The rider's wish for 3D, remembered also while the map style shows the map flat.
    public private(set) var wantsTilt: Bool
    /// Whether the map style offers 3D at all.
    public let canTilt: Bool

    public init(headingUp: Bool, wantsTilt: Bool, canTilt: Bool) {
        self.headingUp = headingUp
        self.wantsTilt = wantsTilt
        self.canTilt = canTilt
    }

    /// The map is shown in 3D. It always has the direction of travel up.
    public var tilted: Bool { wantsTilt && headingUp && canTilt }

    public var pitch: Double { tilted ? Self.tilt : 0 }

    /// “2D/3D”: 3D turns the direction of travel up too; back in 2D it stays up. A map style without
    /// 3D has no such button and keeps the wish as it is.
    public mutating func toggleTilt() {
        guard canTilt else { return }
        wantsTilt = !tilted
        if wantsTilt { headingUp = true }
    }

    /// “Direction of travel up”: north up is the flat map, and turning it up again stays flat. On a
    /// map style without 3D the wish stays, for the next map that has it.
    public mutating func toggleHeadingUp() {
        headingUp.toggle()
        if canTilt { wantsTilt = false }
    }

    /// The margin to add at the top of the free area, so that the middle of what is left below it
    /// (where the map puts its centre) lies at `positionShare` of the free height.
    public static func topMargin(freeHeight: Double) -> Double {
        max(0, (2 * positionShare - 1) * freeHeight)
    }
}
