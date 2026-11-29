import Charts
import SwiftUI
import WattspurKit

extension Color {
    /// A step of the slope of a tour (B-394) or a ride (B-396), with the colours of the line on the map.
    static func routeSlope(_ band: RouteSlope.Band, dark: Bool) -> Color {
        let rgb = band.rgb(dark: dark)
        return Color(red: Double((rgb >> 16) & 0xFF) / 255, green: Double((rgb >> 8) & 0xFF) / 255, blue: Double(rgb & 0xFF) / 255)
    }
}

/// The marks of a ride's elevation chart by slope (B-396): area and line of each piece in the colour
/// of its step, grey without a grade.
struct SlopeMarks: ChartContent {
    let pieces: [RideSlope.Piece]
    /// Where the area starts: the bottom of the y axis.
    let bottom: Double
    let dark: Bool

    var body: some ChartContent {
        ForEach(pieces) { piece in
            let color = piece.band.map { Color.routeSlope($0, dark: dark) } ?? .gray
            ForEach(piece.points) { point in
                if let altitude = point.altitude {
                    AreaMark(x: .value("Distance", point.distanceKm), yStart: .value("Elevation", bottom),
                             yEnd: .value("Elevation", altitude), series: .value("Segment", piece.id))
                        .foregroundStyle(color.opacity(dark ? 0.3 : 0.2))
                    LineMark(x: .value("Distance", point.distanceKm), y: .value("Elevation", altitude),
                             series: .value("Segment", piece.id))
                        .foregroundStyle(color)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                }
            }
        }
    }
}

/// The words for the spot shared by a tour's map and profile (B-392).
enum TourSpotText {
    /// "12.3 km · 540 m · 6 %", without the parts the tour does not know.
    static func line(_ spot: PlannedTourTrack.Spot) -> String {
        var parts = [ValueFormat.distance(spot.distance)]
        if let altitude = spot.altitude { parts.append(metres(altitude)) }
        if let grade = spot.grade { parts.append(percent(grade)) }
        return parts.joined(separator: " · ")
    }

    static func metres(_ value: Double) -> String {
        "\(value.rounded().formatted(.number.precision(.fractionLength(0)))) m"
    }

    /// "6 %", "−4 %", "0 %"
    static func percent(_ grade: Double) -> String {
        let rounded = Int(grade.rounded())
        return "\(rounded < 0 ? "−" : "")\(abs(rounded)) %"
    }
}

/// The elevation profile of a planned tour: each stretch in the colour of its slope (B-394) or the
/// whole line in one colour, with a rule and a dot at the spot the map shows too (B-392). The app
/// adds how the spot is chosen: the pointer on the Mac, the finger on the iPhone and iPad.
struct TourElevationChart: View {
    let pieces: [PlannedTourTrack.ProfilePiece]
    /// Metres along the whole tour.
    let length: Double
    let coloursBySlope: Bool
    /// The one colour without slope colours, and of a stretch without a grade.
    let line: Color
    var spot: PlannedTourTrack.Spot?
    /// The rule at the spot is dashed while it only follows the pointer.
    var dashed = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let heights = pieces.flatMap { $0.points.map(\.altitude) }
        let low = heights.min() ?? 0
        let high = heights.max() ?? 0
        // Some room above and below, at least 10 m, so a flat tour does not look like a mountain.
        let padding = max(10, (high - low) * 0.1)
        Chart {
            ForEach(shown) { piece in
                let color = color(of: piece.band)
                ForEach(piece.points.indices, id: \.self) { index in
                    let point = piece.points[index]
                    AreaMark(x: .value("Distance", point.distance / 1000),
                             yStart: .value("Elevation", low - padding),
                             yEnd: .value("Elevation", point.altitude),
                             series: .value("Segment", piece.id))
                        .foregroundStyle(color.opacity(scheme == .dark ? 0.3 : 0.2))
                    LineMark(x: .value("Distance", point.distance / 1000),
                             y: .value("Elevation", point.altitude),
                             series: .value("Segment", piece.id))
                        .foregroundStyle(color)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                }
            }
            if let spot {
                RuleMark(x: .value("Distance", spot.distance / 1000))
                    .foregroundStyle(Color.primary.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: dashed ? [4, 3] : []))
                if let altitude = spot.altitude {
                    PointMark(x: .value("Distance", spot.distance / 1000), y: .value("Elevation", altitude))
                        .symbolSize(60)
                        // The label colour, not the app's tint, which `.primary` is inside a chart.
                        .foregroundStyle(Color.primary)
                }
            }
        }
        .chartYScale(domain: (low - padding)...(high + padding))
        .chartXScale(domain: 0...max(length / 1000, 0.1))
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let km = value.as(Double.self) {
                        Text(verbatim: "\(km.formatted(.number.precision(.fractionLength(0...1)))) km")
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let metres = value.as(Double.self) { Text(verbatim: TourSpotText.metres(metres)) }
                }
            }
        }
    }

    /// The pieces as drawn: one piece for the whole line without slope colours, so the area under it
    /// has no seams.
    private var shown: [PlannedTourTrack.ProfilePiece] {
        guard !coloursBySlope, let first = pieces.first else { return pieces }
        let points = pieces.dropFirst().reduce(first.points) { $0 + $1.points.dropFirst() }
        return [PlannedTourTrack.ProfilePiece(id: 0, band: nil, points: points)]
    }

    private func color(of band: RouteSlope.Band?) -> Color {
        guard coloursBySlope else { return line }
        return band.map { Color.routeSlope($0, dark: scheme == .dark) } ?? .gray
    }
}

/// What the colours of a tour or a ride by slope mean (B-394): the six steps in percent.
struct SlopeLegend: View {
    /// `false` shows only the colours, for a folded legend.
    var labels = true
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(alignment: .bottom, spacing: labels ? 6 : 2) {
            ForEach(RouteSlope.Band.allCases, id: \.self) { band in
                VStack(spacing: 2) {
                    Capsule()
                        .fill(Color.routeSlope(band, dark: scheme == .dark))
                        .frame(width: labels ? 28 : 10, height: labels ? 4.5 : 4)
                    if labels {
                        Text(verbatim: Self.label(band))
                            .font(.caption2)
                            .monospacedDigit()
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
            }
            if labels {
                Text(verbatim: "%")
                    .font(.caption2)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Colored by slope: blue downhill, green flat, then yellow, orange and red to purple from 15 percent"))
    }

    private static func label(_ band: RouteSlope.Band) -> String {
        switch band {
        case .downhill: "< −3"
        case .flat: "±3"
        case .gentle: "3–6"
        case .climb: "6–10"
        case .steep: "10–15"
        case .severe: "> 15"
        }
    }
}
