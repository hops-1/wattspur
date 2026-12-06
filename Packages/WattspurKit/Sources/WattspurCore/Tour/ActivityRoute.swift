import Foundation

/// What the Live Activity of a recording shows of the tour it follows (B-376, design “A” of B-402):
/// the next turn with its distance in place of the usual figures, or how far off the line the ride
/// is, or that the destination was reached; else only what is left of the tour. Made from what the
/// app's navigation shows (`RouteGuidance.Display`) and stored in the activity's content, so it is
/// small and has no times.
///
/// The activity is updated every few seconds anyway; this type tells the controller when
/// something changed that must not wait for that: a new turn, another phase, or a distance that
/// crossed one of the steps 500, 200 and 50 m or reached the turn (`level`).
public struct ActivityRoute: Codable, Hashable, Sendable {
    public enum Phase: String, Codable, Sendable {
        /// A turn is ahead on the line.
        case turn
        /// On or not yet on the line, no turn left: only the rest of the tour.
        case remaining
        /// Left the line.
        case off
        /// The destination was reached.
        case arrived
    }

    /// How close the next turn is, in the steps the activity is brought up to date at.
    public enum Level: Int, Sendable, Comparable {
        case now, within50, within200, within500, far

        public static func < (a: Level, b: Level) -> Bool { a.rawValue < b.rawValue }

        public init(metres: Int) {
            self = switch metres {
            case ...20: .now
            case ...50: .within50
            case ...200: .within200
            case ...500: .within500
            default: .far
            }
        }
    }

    public var phase: Phase
    /// The next turn; with `.turn` only.
    public var hint: RouteGuidance.Hint?
    /// The turn right behind it (`RouteGuidance.Next.then`).
    public var then: RouteGuidance.Hint?
    /// Metres as the screen shows them (`RouteGuidance.shownMetres`): to the turn with `.turn`, to
    /// the line with `.off` (`nil` before the first position).
    public var metres: Int?
    /// Metres of the tour still to ride, to 100 m.
    public var remaining: Int
    /// Where the line lies from the own position, with `.off` (B-378): the activity cannot turn an
    /// arrow to the course, so it names the direction.
    public var compass: Compass?

    public init(phase: Phase, hint: RouteGuidance.Hint? = nil, then: RouteGuidance.Hint? = nil,
                metres: Int? = nil, remaining: Int, compass: Compass? = nil) {
        self.compass = compass
        self.phase = phase
        self.hint = hint
        self.then = then
        self.metres = metres
        self.remaining = remaining
    }

    public init(_ display: RouteGuidance.Display) {
        remaining = Int((display.remaining / 100).rounded()) * 100
        switch display.stage {
        case .onRoute(let next?):
            phase = .turn
            hint = next.hint
            then = next.then
            metres = RouteGuidance.shownMetres(next.metres)
        case .onRoute(nil), .approaching:
            phase = .remaining
        case .offRoute(let metresToRoute):
            phase = .off
            metres = display.back?.metres ?? metresToRoute.map(RouteGuidance.shownMetres)
            compass = display.back?.compass
        case .arrived:
            phase = .arrived
        }
    }

    /// How close the turn is; `.far` without a turn.
    public var level: Level {
        guard phase == .turn, let metres else { return .far }
        return Level(metres: metres)
    }

    /// Whether the activity must be updated now: another phase or turn, or a closer step of the
    /// distance to the turn. Not when the turn only got closer within a step, nor when it got
    /// further away.
    public func needsUpdate(after previous: ActivityRoute?) -> Bool {
        guard let previous else { return true }
        return phase != previous.phase || hint != previous.hint || then != previous.then || compass != previous.compass || level != previous.level
    }
}
