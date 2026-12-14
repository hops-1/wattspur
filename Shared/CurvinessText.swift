import Foundation
import WattspurCore

extension Curviness {
    /// "Straight road", "Curvy" or "Very curvy".
    var title: String {
        switch self {
        case .straight: String(localized: "Straight road")
        case .curvy: String(localized: "Curvy")
        case .veryCurvy: String(localized: "Very curvy")
        }
    }

    /// "Very curvy · 320 per km", for a ride and for a planned tour (B-419).
    static func text(perKm: Double) -> String {
        "\(Curviness(perKm: perKm).title) · \(Int(perKm.rounded())) \(String(localized: "per km"))"
    }
}
