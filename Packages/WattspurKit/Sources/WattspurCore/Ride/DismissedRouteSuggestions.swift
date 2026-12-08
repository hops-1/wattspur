import Foundation

/// The route suggestions the rider sent away with "Not Now", kept as one comma-separated text (B-121).
/// A suggestion stays away while its reference ride is one of the rides it had then, so it comes
/// back only for new rides.
public enum DismissedRouteSuggestions {
    /// More than this are forgotten, oldest first.
    static let limit = 3_000

    public static func ids(_ raw: String) -> Set<UUID> {
        Set(raw.split(separator: ",").compactMap { UUID(uuidString: String($0)) })
    }

    public static func adding(_ suggestion: RouteGrouping.Suggestion, to raw: String) -> String {
        let known = raw.split(separator: ",").map(String.init)
        let added = suggestion.members.map(\.uuidString).filter { !known.contains($0) }
        return (known + added).suffix(limit).joined(separator: ",")
    }
}
