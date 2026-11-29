import Foundation

/// How steep a line is: the steps of the colours on the map and in the elevation profile, the same
/// on every device, for planned tours (B-394, `PlannedTourTrack`) and recorded rides (B-396,
/// `RideSlope`).
public enum RouteSlope {
    /// The steps, from downhill to very steep.
    public enum Band: Int, Sendable, Equatable, CaseIterable {
        case downhill, flat, gentle, climb, steep, severe

        /// The grade in percent from which each step above `downhill` starts: -3 for `flat`, then
        /// 3, 6, 10 and 15. A grade on a limit belongs to the step above it.
        public static let limits: [Double] = [-3, 3, 6, 10, 15]

        /// The step of a grade in percent, positive uphill.
        public init(grade: Double) {
            self = Band(rawValue: Self.limits.filter { grade >= $0 }.count) ?? .severe
        }

        /// The colour of the step as 0xRRGGBB: blue downhill, green flat, then yellow, orange and
        /// red to purple for the steepest. Here and not only in `WattspurMap`, because the elevation
        /// profile in `Shared/` draws with it too.
        public func rgb(dark: Bool) -> UInt32 {
            switch self {
            case .downhill: dark ? 0x5AA2FF : 0x1565C0
            case .flat: dark ? 0x5BD075 : 0x2E9E44
            case .gentle: dark ? 0xFFD43B : 0xE0A100
            case .climb: dark ? 0xFF922B : 0xE8590C
            case .steep: dark ? 0xFF5A5F : 0xC81D25
            case .severe: dark ? 0xC08BFF : 0x8E3FC9
            }
        }
    }

    /// A piece of the line in one step; `band` is `nil` where the line has no height.
    public typealias Stretch = RideMotion.Stretch<Band?>

    /// Each height replaced by the median of a few heights around it, as for the ascent, so a single
    /// jump in a file makes no steep stretch. The window shrinks on both sides alike towards the
    /// ends: a one-sided window would flatten a climb that starts or ends the line.
    static func smoothed(_ heights: [Double],
                         width: Int = GPXSummaryParameters.standard.altitudeMedianPoints) -> [Double] {
        heights.indices.map { i in
            let half = min(width / 2, i, heights.count - 1 - i)
            return heights[(i - half)...(i + half)].sorted()[half]
        }
    }
}
