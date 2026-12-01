import Foundation

/// The step before the web converter (B-404). The Google Maps iPhone app shares a link that holds
/// start and destination only (`maps.google.com/?saddr=…&daddr=…`), and the converter refuses it. A
/// desktop browser that opens it ends on the long form, `/maps/dir/…/data=!4m…`, which the converter
/// reads. The app opens the link that way and takes the address once Google Maps wrote it. These
/// rules say which address that is and what the web view may follow on the way.
public enum GoogleRouteAddress {
    /// Whether an address is the long form the converter reads: directions on a Google domain with
    /// the route data in the path. `data=!4m…` is the block for directions; without it, as in
    /// `data=!3m1!4b1`, the address only says how the map looks.
    public static func isLongForm(_ url: URL) -> Bool {
        guard isGoogle(url), url.path().hasPrefix("/maps/dir/") else { return false }
        return url.path().split(separator: "/").contains { $0.hasPrefix("data=") && $0.contains("!4m") }
    }

    /// The long form as it is handed on: without the query, which only tracks where the visit came
    /// from. The route is in the path.
    public static func trimmed(_ url: URL) -> URL {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return url }
        parts.query = nil
        parts.fragment = nil
        return parts.url ?? url
    }

    /// The address the web view opens for a shared link: the link itself, by https.
    public static func start(for link: URL) -> URL {
        guard link.scheme?.lowercased() == "http",
              var parts = URLComponents(url: link, resolvingAgainstBaseURL: false) else { return link }
        parts.scheme = "https"
        return parts.url ?? link
    }

    /// Whether the web view may show an address as its page: Google by https, which includes the
    /// cookie question and the short links. Nothing else, and no link into another app.
    public static func allows(_ url: URL) -> Bool {
        url.absoluteString == "about:blank" || isGoogle(url)
    }

    private static func isGoogle(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", url.port == nil, var host = url.host()?.lowercased() else {
            return false
        }
        if host.hasSuffix(".") { host.removeLast() }
        if host == "goo.gl" || host == "maps.app.goo.gl" { return true }
        // The whole host, so that `google.example.com` or `google.com.example.org` do not count.
        return host.wholeMatch(of: /([a-z0-9-]+\.)?google\.(com|[a-z]{2}|co\.[a-z]{2}|com\.[a-z]{2})/) != nil
    }
}
