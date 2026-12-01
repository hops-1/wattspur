import Foundation

/// The rules of the web converter behind the test switch “Google routes via mapstogpx.com” (B-404).
/// The app shows the page and the user operates it: Wattspur fills in nothing, runs no script there and
/// sends no request of its own to the converter. These rules say what the web view may follow and which
/// downloaded file becomes a tour. The step before, at Google Maps, is `GoogleRouteAddress`.
public struct RouteConverter: Sendable, Equatable {
    /// The converter Nils chose.
    public static let mapstogpx = RouteConverter(page: URL(string: "https://mapstogpx.com/")!)

    /// The page the app shows first.
    public let page: URL

    public init(page: URL) {
        self.page = page
    }

    /// What the web view does with an address.
    public enum Step: Sendable, Equatable {
        case show, download, openOutside, block
    }

    /// Whether an address belongs to the converter: the page's scheme and port, and its host or a
    /// name below it.
    public func owns(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == page.scheme?.lowercased(), url.port == page.port,
              let host = url.host()?.lowercased(), let own = page.host()?.lowercased() else { return false }
        return host == own || host.hasSuffix("." + own)
    }

    /// For the page itself (not the frames inside it): its own addresses are shown or downloaded; a
    /// link or form the user tapped that leads elsewhere opens outside the app; anything else, such as
    /// a redirect to another site, is not followed.
    public func step(to url: URL, tapped: Bool, download: Bool) -> Step {
        if download { return owns(url) ? .download : .block }
        if owns(url) || url.absoluteString == "about:blank" { return .show }
        let opens = ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "")
        return tapped && opens ? .openOutside : .block
    }

    /// For an answer of a server: a file (an attachment, or something a web view cannot show) is
    /// downloaded only from the converter.
    public func step(forAnswerFrom url: URL, disposition: String?, canShow: Bool) -> Step {
        let attachment = disposition?.trimmingCharacters(in: .whitespaces).lowercased().hasPrefix("attachment") ?? false
        guard attachment || !canShow else { return .show }
        return owns(url) ? .download : .block
    }

    /// The largest file taken, as for any GPX file.
    public static var maxFileSize: Int { GPXRideImporter.defaultMaxFileSize }

    /// How much of a file `isGPXFile(head:size:)` needs.
    public static var sniffLength: Int { SharedDrop.sniffLength }

    /// Whether a downloaded file is taken: a GPX file within the size limit, told from its first bytes.
    public static func isGPXFile(head: Data, size: Int) -> Bool {
        size <= maxFileSize && SharedItem.isGPX(head)
    }
}
