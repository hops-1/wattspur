import SwiftUI
import WattspurCore
import WattspurKit

/// The words and numbers of the page “planned vs. ridden” (B-409).
enum TourComparisonText {
    /// “9.4”: the place along the ride, in kilometres with one decimal.
    static func place(_ metres: Double) -> String {
        (metres / 1000).formatted(.number.precision(.fractionLength(1)))
    }

    /// “+ 0.8 km” or “− 0.1 km”; “0 km” for less than 50 m.
    static func difference(_ metres: Double) -> String {
        guard abs(metres) >= 50 else { return ValueFormat.distance(0) }
        return "\(metres > 0 ? "+" : "−") \(ValueFormat.distance(abs(metres)))"
    }

    /// “+ 26 m”, “− 12 m”, “0 m”.
    static func ascentDifference(_ metres: Int) -> String {
        metres == 0 ? TourSpotText.metres(0) : "\(metres > 0 ? "+" : "−") \(TourSpotText.metres(Double(abs(metres))))"
    }

    static func share(_ share: Double) -> String { "\(Int((share * 100).rounded())) %" }

    static func title(_ deviation: TourComparison.Deviation) -> String {
        let place = place(deviation.startMetres)
        return switch deviation.kind {
        case .detour: String(localized: "Detour at km \(place)")
        case .shortcut: String(localized: "Shortcut at km \(place)")
        case .open: String(localized: "Off the tour at km \(place)")
        }
    }

    static func detail(_ deviation: TourComparison.Deviation) -> String {
        switch deviation.kind {
        case .detour:
            let planned = ValueFormat.distance(deviation.plannedLength ?? 0)
            return String(localized: "instead of \(planned) planned")
        case .shortcut:
            let left = ValueFormat.distance(deviation.plannedLength ?? 0)
            return String(localized: "\(left) of the tour left out")
        case .open:
            return String(localized: "\(ValueFormat.distance(deviation.riddenLength)) off the tour")
        }
    }

    static func title(_ stretch: TourComparison.NotRidden) -> String {
        stretch.reachesEnd
            ? String(localized: "Tour not ridden to the end")
            : String(localized: "Not ridden at km \(place(stretch.fromMetres))")
    }

    static func detail(_ stretch: TourComparison.NotRidden) -> String {
        String(localized: "\(ValueFormat.distance(stretch.length)) of the tour")
    }
}

/// One ride against the tour it followed (B-409, design “A” of B-402): the map with both lines and
/// the places where the ride left the tour, a table with the figures of both, and one row for each
/// deviation and each stretch not ridden. The comparison is worked out off the main thread; the map
/// comes from each app (`map`), because `Shared/` has no MapKit.
struct TourComparisonPage<MapContent: View>: View {
    let input: TourComparisonInput
    /// The map for the tour line, the ride parts and the deviations (coordinates, in order).
    let map: (_ tour: [PlannedTour.Point], _ ride: [[RoutePoint]], _ deviations: [[RoutePoint]]) -> MapContent

    @Environment(\.colorScheme) private var scheme
    @State private var comparison: TourComparison?
    @State private var finished = false

    private var deviationColour: Color {
        scheme == .dark ? Color(red: 1, green: 0.63, blue: 0.25) : Color(red: 0.71, green: 0.33, blue: 0)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                mapBlock
                if let comparison {
                    figures(comparison)
                    rows(comparison)
                } else if finished {
                    Text("This ride and tour have no line to compare.")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .task(id: input.id) {
            let value = input
            comparison = await Task.detached(priority: .userInitiated) { value.compare() }.value
            finished = true
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: input.rideName)
                .font(.title3.bold())
                .lineLimit(2)
            Text("Tour “\(input.tourName)”")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    private var mapBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            map(input.tourPoints, input.ride.segments, comparison?.deviations.map(\.points) ?? [])
                .frame(height: 340)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Map of the planned tour and the ride"))
            HStack(spacing: 14) {
                legend(PlannedTourColor.line(scheme), "Planned")
                legend(scheme == .dark ? Color(red: 1, green: 0.31, blue: 0.63) : Color(red: 0.76, green: 0.09, blue: 0.49), "Ridden")
                legend(deviationColour, "Deviation")
            }
            .font(.footnote)
        }
    }

    private func legend(_ colour: Color, _ title: LocalizedStringKey) -> some View {
        HStack(spacing: 5) {
            Capsule().fill(colour).frame(width: 18, height: 5)
            Text(title).foregroundStyle(.secondary)
        }
    }

    // MARK: - Figures

    private func figures(_ comparison: TourComparison) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Grid(alignment: .trailing, horizontalSpacing: 14, verticalSpacing: 6) {
                GridRow {
                    Text("").gridColumnAlignment(.leading)
                    Text("Planned").foregroundStyle(.secondary)
                    Text("Ridden").foregroundStyle(.secondary)
                    Text("Difference").foregroundStyle(.secondary)
                }
                .font(.footnote)
                GridRow {
                    Text("Distance").gridColumnAlignment(.leading)
                    Text(verbatim: ValueFormat.distance(input.tourDistance))
                    Text(verbatim: ValueFormat.distance(input.rideDistance))
                    Text(verbatim: TourComparisonText.difference(input.rideDistance - input.tourDistance))
                        .fontWeight(.semibold)
                }
                if let planned = input.tourAscent, let ridden = input.rideAscent {
                    GridRow {
                        Text("Ascent").gridColumnAlignment(.leading)
                        Text(verbatim: TourSpotText.metres(Double(planned)))
                        Text(verbatim: TourSpotText.metres(Double(ridden)))
                        Text(verbatim: TourComparisonText.ascentDifference(ridden - planned))
                            .fontWeight(.semibold)
                    }
                }
            }
            .monospacedDigit()
            Divider()
            Text("\(TourComparisonText.share(comparison.onTourShare)) of the ride on the tour")
                .font(.callout.weight(.semibold))
        }
        .padding(12)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Deviations

    @ViewBuilder
    private func rows(_ comparison: TourComparison) -> some View {
        if comparison.followedTour {
            Label("The ride followed the tour.", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
        } else {
            VStack(spacing: 8) {
                ForEach(comparison.deviations) { deviation in
                    row(title: TourComparisonText.title(deviation), detail: TourComparisonText.detail(deviation),
                        value: deviation.difference.map(TourComparisonText.difference))
                }
                ForEach(comparison.notRidden) { stretch in
                    row(title: TourComparisonText.title(stretch), detail: TourComparisonText.detail(stretch), value: nil)
                }
            }
        }
    }

    private func row(title: String, detail: String, value: String?) -> some View {
        HStack(spacing: 10) {
            Capsule().fill(deviationColour).frame(width: 4, height: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: title).font(.callout.weight(.semibold))
                Text(verbatim: detail).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            if let value { Text(verbatim: value).font(.callout.weight(.semibold)).monospacedDigit() }
        }
        .padding(10)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }
}
