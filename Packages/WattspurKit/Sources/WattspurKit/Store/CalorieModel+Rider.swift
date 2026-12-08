import WattspurCore

extension CalorieMode {
    /// "With profile" is built (B-067) but not offered yet: the factor and the time share are
    /// still to be checked against the Flow app (V-01, analysis of 25.10.2026). Switching this
    /// on shows the setting in "Calculation" and lets the stored mode count.
    public static let withProfileAvailable = false
}

extension CalorieModel {
    /// The stored mode counts only while "with profile" is offered; otherwise it is "from work".
    public init(mode: CalorieMode, rider: Rider?) {
        self.init(mode: CalorieMode.withProfileAvailable ? mode : .fromWork, profile: rider?.bodyProfile)
    }
}
