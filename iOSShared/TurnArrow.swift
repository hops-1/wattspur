import SwiftUI
import WattspurCore

/// Shared with the widget extension: the Live Activity draws the same arrows as the app (B-376).
/// The arrow of a turn hint, drawn in a square, in the current foreground style.
struct TurnArrow: View {
    var hint: RouteGuidance.Hint

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            TurnArrowShape(hint: hint)
                .stroke(style: StrokeStyle(lineWidth: side * 3.2 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: side, height: side)
        }
        .accessibilityElement(children: .ignore)
    }
}

/// The lines of the arrow on a grid of 24, drawn for a right turn and mirrored for a left one.
struct TurnArrowShape: Shape {
    var hint: RouteGuidance.Hint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func point(_ x: Double, _ y: Double) -> CGPoint {
            let across = hint.direction == .right ? x : 24 - x
            return CGPoint(x: rect.minX + rect.width * across / 24, y: rect.minY + rect.height * y / 24)
        }
        func head(_ a: CGPoint, _ tip: CGPoint, _ b: CGPoint) {
            path.move(to: a)
            path.addLine(to: tip)
            path.addLine(to: b)
        }
        switch hint.kind {
        case .slight:
            path.move(to: point(8, 22))
            path.addLine(to: point(8, 15))
            path.addCurve(to: point(10, 11), control1: point(8, 13.5), control2: point(8.8, 12.2))
            path.addLine(to: point(17, 4))
            head(point(10.5, 4), point(17, 4), point(17, 10.5))
        case .normal:
            path.move(to: point(7, 22))
            path.addLine(to: point(7, 12))
            path.addCurve(to: point(11, 8), control1: point(7, 9.4), control2: point(8.4, 8))
            path.addLine(to: point(19, 8))
            head(point(14, 3), point(19, 8), point(14, 13))
        case .sharp:
            path.move(to: point(6, 22))
            path.addLine(to: point(6, 8))
            path.addCurve(to: point(11.5, 6.5), control1: point(6, 4.5), control2: point(9.5, 4.5))
            path.addLine(to: point(18, 15))
            head(point(18.5, 8), point(18, 15), point(11, 14.5))
        case .uTurn:
            path.move(to: point(6, 22))
            path.addLine(to: point(6, 10))
            path.addCurve(to: point(12, 4), control1: point(6, 6.7), control2: point(8.7, 4))
            path.addCurve(to: point(18, 10), control1: point(15.3, 4), control2: point(18, 6.7))
            path.addLine(to: point(18, 17))
            head(point(13.5, 12.5), point(18, 17), point(22.5, 12.5))
        }
        return path
    }
}
