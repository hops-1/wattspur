import Foundation

/// Hands a shared Google Maps link from the share extension to the app, while the test switch is on
/// (B-404). Both use the App Group's defaults: the switch and the waiting link live there. A link is
/// taken once and is forgotten after an hour, so an old one does not come up days later.
public struct RouteLinkDrop {
    /// The key of the switch; off unless the user turns it on.
    public static let switchKey = "googleRouteConverter"
    static let linkKey = "sharedRouteLink"
    static let dateKey = "sharedRouteLinkDate"
    /// How long a link waits for the app, in seconds.
    public static let lifetime: TimeInterval = 3600

    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public var isOn: Bool { defaults.bool(forKey: Self.switchKey) }

    /// Switches off and forgets a waiting link.
    public func switchOff() {
        defaults.removeObject(forKey: Self.switchKey)
        forget()
    }

    /// Keeps a link for the app when the switch is on and it leads to Google Maps; returns whether it did.
    @discardableResult
    public func offer(_ url: URL, now: Date = .now) -> Bool {
        guard isOn, SharedItem.linkSource(of: url) == .googleMaps else { return false }
        defaults.set(url.absoluteString, forKey: Self.linkKey)
        defaults.set(now.timeIntervalSinceReferenceDate, forKey: Self.dateKey)
        return true
    }

    /// The waiting link, once: nil without one, with the switch off, or when it is too old.
    public func take(now: Date = .now) -> URL? {
        guard let text = defaults.string(forKey: Self.linkKey) else { return nil }
        let age = now.timeIntervalSinceReferenceDate - defaults.double(forKey: Self.dateKey)
        forget()
        guard isOn, age >= -Self.lifetime, age <= Self.lifetime, let url = URL(string: text),
              SharedItem.linkSource(of: url) == .googleMaps else { return nil }
        return url
    }

    private func forget() {
        defaults.removeObject(forKey: Self.linkKey)
        defaults.removeObject(forKey: Self.dateKey)
    }
}
