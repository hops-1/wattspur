import Foundation

/// How steep a planned tour is along its line (B-394): the steps of the colours on the map and in
/// the elevation profile, the same on every device. `PlannedTourTrack` works out the grades.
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

    /// A piece of the line in one step; `band` is `nil` where the tour has no height.
    public typealias Stretch = RideMotion.Stretch<Band?>
}
