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
