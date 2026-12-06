import SwiftUI
import WattspurCore

/// What the info window of the recording shows while navigating (B-375, design “B” of B-374): the
/// next turn with its distance and what is left of the tour, or what is left alone while the rider
/// is not on the line, or “Destination reached”. The × beside it ends the navigation.
struct NavigationHint: View {
    /// `nil` for the moment the turns of the tour are worked out.
    var display: RouteGuidance.Display?
    /// The course of the GPS in degrees, to turn the arrow of the way back to the direction of travel.
    var course: Double?
    /// Smaller, in the bar of the landscape recording; the rest then gets a line of its own.
    var compact = false
    var end: () -> Void
    @Environment(\.colorScheme) private var scheme

    private var tile: CGFloat { compact ? 54 : 68 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Group {
                    switch display?.stage {
                    case .onRoute(let next?): turn(next)
                    case .arrived: arrived
                    case .approaching, .offRoute, .onRoute(nil): rest
                    case nil: ProgressView().frame(maxWidth: .infinity)
                    }
                }
                .accessibilityElement(children: .combine)
                closeButton
            }
            .frame(height: tile)
            if compact, let line = secondLine {
                Text(verbatim: line)
                    .font(.system(size: 17, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    private func turn(_ next: RouteGuidance.Next) -> some View {
        HStack(spacing: 10) {
            TurnArrow(hint: next.hint)
                .foregroundStyle(.white)
                .frame(width: tile * 0.74, height: tile * 0.74)
                .frame(width: tile, height: tile)
                .background(PlannedTourColor.banner(scheme), in: .rect(cornerRadius: tile * 0.3))
                .accessibilityLabel(Text(verbatim: NavigationText.turn(next.hint)))
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: NavigationText.distance(next.metres))
                    .font(.system(size: compact ? (next.then == nil ? 38 : 32) : 42, weight: .bold))
                    .monospacedDigit()
                if let then = next.then {
                    HStack(spacing: 5) {
                        Text("then")
                        TurnArrow(hint: then)
                            .foregroundStyle(Color.primary)
                            .frame(width: compact ? 19 : 22, height: compact ? 19 : 22)
                            .accessibilityLabel(Text(verbatim: NavigationText.turn(then)))
                    }
                    .font(.system(size: compact ? 15 : 18, weight: .semibold))
                    .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !compact, let display {
                VStack(alignment: .trailing, spacing: 0) {
                    Text("to go")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                    Text(verbatim: RideFormat.distance(display.remaining))
                        .font(.system(size: 21, weight: .bold))
                    if let ascent = display.remainingAscent {
                        Text(verbatim: "↗ \(RideFormat.ascent(ascent))")
                            .font(.system(size: 17, weight: .semibold))
                            .accessibilityLabel(Text("Ascent to go \(RideFormat.ascent(ascent))"))
                    }
                }
                .monospacedDigit()
                .lineLimit(1)
                .fixedSize()
            }
        }
    }

    /// Not on the line, off it, or no turn left: only what is left of the tour.
    private var rest: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                if let back = display?.back {
                    backRow(back)
                } else {
                    Text("to go on the tour")
                        .font(.system(size: compact ? 12 : 13))
                        .foregroundStyle(.secondary)
                }
                Text(verbatim: display.map { RideFormat.distance($0.remaining) } ?? "–")
                    .font(.system(size: compact ? 38 : 40, weight: .bold))
                    .foregroundStyle(PlannedTourColor.line(scheme))
                    .monospacedDigit()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !compact, let ascent = display?.remainingAscent {
                VStack(alignment: .trailing, spacing: 0) {
                    Text("Ascent to go")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                    Text(verbatim: "↗ \(RideFormat.ascent(ascent))")
                        .font(.system(size: 26, weight: .bold))
                        .monospacedDigit()
                }
                .lineLimit(1)
                .fixedSize()
            }
        }
    }

    /// Off the line (B-378): the way back, with an arrow turned to the course when the GPS has one.
    private func backRow(_ back: RouteGuidance.Back) -> some View {
        HStack(spacing: 5) {
            Image(systemName: "location.north.fill")
                .rotationEffect(.degrees(course.map { back.bearing - $0 } ?? back.bearing))
                .accessibilityHidden(true)
            Text("\(NavigationText.distance(Double(back.metres))) to the route · \(NavigationText.compass(back.compass))")
        }
        .font(.system(size: compact ? 12 : 13, weight: .semibold))
        .foregroundStyle(Color.orange)
    }

    private var arrived: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Destination reached")
                .font(.system(size: compact ? 22 : 28, weight: .bold))
            if let display {
                Group {
                    if compact {
                        Text(verbatim: RideFormat.distance(display.length))
                    } else {
                        Text("\(RideFormat.distance(display.length)) · the recording goes on")
                    }
                }
                .font(.system(size: compact ? 13 : 15))
                .foregroundStyle(.secondary)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Below the hint in landscape: the rest beside a turn, else the ascent still to go.
    private var secondLine: String? {
        guard let display else { return nil }
        let ascent = display.remainingAscent.map(RideFormat.ascent)
        switch display.stage {
        case .onRoute(.some):
            let rest = String(localized: "\(RideFormat.distance(display.remaining)) to go")
            return ascent.map { "\(rest) · ↗ \($0)" } ?? rest
        case .approaching, .onRoute(nil):
            return ascent.map { "\(String(localized: "Ascent to go")) ↗ \($0)" }
        case .offRoute:
            return ascent.map { "\(String(localized: "Ascent to go")) ↗ \($0)" }
        case .arrived:
            return nil
        }
    }

    private var closeButton: some View {
        Button(action: end) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold))
                .frame(width: 44, height: 44)
                .background(Color(.tertiarySystemFill), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("End Navigation"))
    }
}

/// The texts of the navigation that are no plain view texts.
enum NavigationText {
    /// “120 m”, or “1.2 km” from a kilometre on, in steps that do not flicker.
    static func distance(_ metres: Double) -> String {
        let shown = RouteGuidance.shownMetres(metres)
        return shown < 1000 ? RideFormat.ascent(shown) : RideFormat.distance(Double(shown))
    }

    /// “west”, as the way back names its direction.
    static func compass(_ compass: Compass) -> String { ActivityRouteText.compass(compass) }

    /// The name of a turn, for VoiceOver.
    static func turn(_ hint: RouteGuidance.Hint) -> String {
        switch (hint.kind, hint.direction) {
        case (.slight, .left): String(localized: "Slight left")
        case (.slight, .right): String(localized: "Slight right")
        case (.normal, .left): String(localized: "Turn left")
        case (.normal, .right): String(localized: "Turn right")
        case (.sharp, .left): String(localized: "Sharp left")
        case (.sharp, .right): String(localized: "Sharp right")
        case (.uTurn, .left): String(localized: "U-turn to the left")
        case (.uTurn, .right): String(localized: "U-turn to the right")
        }
    }
}

extension PlannedTourColor {
    /// The blue behind white text and arrows (design B-374): a step darker in dark mode than the line.
    static func banner(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0x1B / 255, green: 0x5B / 255, blue: 0xB0 / 255) : line(.light)
    }
}
