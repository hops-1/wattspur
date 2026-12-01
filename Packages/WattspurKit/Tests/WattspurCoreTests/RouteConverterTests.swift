import Foundation
import Testing
@testable import WattspurCore
import TestFixtures

/// The test switch for the web converter (B-404). All links are made up.
@Suite("Route converter")
struct RouteConverterTests {
    let converter = RouteConverter.mapstogpx

    private func url(_ text: String) throws -> URL { try #require(URL(string: text)) }

    @Test("Only the converter's own addresses belong to it")
    func owns() throws {
        #expect(converter.owns(try url("https://mapstogpx.com/load.php?d=default")))
        #expect(converter.owns(try url("https://www.mapstogpx.com/")))
        #expect(converter.owns(try url("https://MapsToGPX.com/index.php")))
        for other in ["http://mapstogpx.com/", "https://mapstogpx.com.example.org/", "https://notmapstogpx.com/",
                      "https://mapstogpx.com:8443/", "https://example.org/mapstogpx.com", "mailto:a@mapstogpx.com",
                      "data:text/plain,x"] {
            #expect(!converter.owns(try url(other)), "\(other)")
        }
    }

    @Test("The page is shown, tapped links elsewhere open outside, redirects elsewhere are not followed")
    func navigation() throws {
        #expect(converter.step(to: try url("https://mapstogpx.com/load.php"), tapped: false, download: false) == .show)
        #expect(converter.step(to: try url("about:blank"), tapped: false, download: false) == .show)
        #expect(converter.step(to: try url("https://example.org/donate"), tapped: true, download: false) == .openOutside)
        #expect(converter.step(to: try url("mailto:a@example.org"), tapped: true, download: false) == .openOutside)
        #expect(converter.step(to: try url("https://example.org/ad"), tapped: false, download: false) == .block)
        #expect(converter.step(to: try url("someapp://open"), tapped: true, download: false) == .block)
    }

    @Test("Only the converter may send a file")
    func downloads() throws {
        let own = try url("https://mapstogpx.com/load.php")
        let other = try url("https://example.org/file.gpx")
        #expect(converter.step(to: own, tapped: true, download: true) == .download)
        #expect(converter.step(to: other, tapped: true, download: true) == .block)
        #expect(converter.step(forAnswerFrom: own, disposition: "attachment;filename=x.gpx", canShow: false) == .download)
        #expect(converter.step(forAnswerFrom: own, disposition: " Attachment", canShow: true) == .download)
        #expect(converter.step(forAnswerFrom: own, disposition: nil, canShow: false) == .download)
        #expect(converter.step(forAnswerFrom: own, disposition: nil, canShow: true) == .show)
        #expect(converter.step(forAnswerFrom: own, disposition: "inline", canShow: true) == .show)
        #expect(converter.step(forAnswerFrom: other, disposition: "attachment", canShow: true) == .block)
        #expect(converter.step(forAnswerFrom: other, disposition: nil, canShow: true) == .show)
    }

    @Test("A downloaded file is taken when it is GPX and not too large; then it reads as a planned tour")
    func file() throws {
        let data = try GPXFixture.data("converted-planned-tour")
        let head = Data(data.prefix(RouteConverter.sniffLength))
        #expect(RouteConverter.isGPXFile(head: head, size: data.count))
        #expect(!RouteConverter.isGPXFile(head: head, size: RouteConverter.maxFileSize + 1))
        #expect(!RouteConverter.isGPXFile(head: Data("<html><body>Error</body></html>".utf8), size: 40))
        #expect(!RouteConverter.isGPXFile(head: Data(), size: 0))
        #expect(PlannedTourReader.content(of: data).isTourWithoutAsking)
        #expect(try PlannedTourReader().read(data).points.count > 80)
    }
}

/// The step at Google Maps before the converter.
@Suite("Google route address")
struct GoogleRouteAddressTests {
    private let long = "https://www.google.com/maps/dir/52.5163,13.3777/Alexanderplatz,+Berlin/@52.51,13.39,14z/"
        + "data=!4m9!4m8!1m0!1m5!1m1!1s0x0:0x0!2m2!1d13.41!2d52.52!3e1"

    private func url(_ text: String) throws -> URL { try #require(URL(string: text)) }

    @Test("The long form is recognised on Google's domains")
    func longForm() throws {
        #expect(GoogleRouteAddress.isLongForm(try url(long)))
        #expect(GoogleRouteAddress.isLongForm(try url(long + "?entry=ttu")))
        #expect(GoogleRouteAddress.isLongForm(try url(long.replacingOccurrences(of: "google.com", with: "google.co.uk"))))
        #expect(GoogleRouteAddress.isLongForm(try url("https://www.google.de/maps/dir/A/B/data=!3m1!4b1!4m2!4m1!3e1")))
    }

    @Test("Anything else is not the long form")
    func otherForms() throws {
        for other in [
            // As the iPhone app shares it, and as the page shows it first.
            "https://maps.google.com/?saddr=52.5163,13.3777&daddr=Alexanderplatz&dirflg=b",
            "https://www.google.com/maps?saddr=52.5163,13.3777&daddr=Alexanderplatz&dirflg=b",
            "https://maps.app.goo.gl/AbCdEf123",
            // Directions without route data, or with the map's look only.
            "https://www.google.com/maps/dir/A/B/@52.5,13.4,14z",
            "https://www.google.com/maps/dir/A/B/@52.5,13.4,14z/data=!3m1!4b1",
            // A place, not a route.
            "https://www.google.com/maps/place/A/@52.5,13.4,14z/data=!4m6!3m5",
            // The long form elsewhere, or in clear text.
            "https://google.example.org/maps/dir/A/B/data=!4m2",
            "https://www.google.com.example.org/maps/dir/A/B/data=!4m2",
            "http://www.google.com/maps/dir/A/B/data=!4m2",
        ] {
            #expect(!GoogleRouteAddress.isLongForm(try url(other)), "\(other)")
        }
    }

    @Test("The long form is handed on without its query")
    func trimmed() throws {
        #expect(GoogleRouteAddress.trimmed(try url(long + "?entry=ttu&g_ep=abc#x")) == (try url(long)))
        #expect(GoogleRouteAddress.trimmed(try url(long)) == (try url(long)))
    }

    @Test("A shared link opens by https")
    func start() throws {
        #expect(GoogleRouteAddress.start(for: try url("http://maps.google.com/?daddr=A"))
            == (try url("https://maps.google.com/?daddr=A")))
        #expect(GoogleRouteAddress.start(for: try url("https://maps.app.goo.gl/AbC"))
            == (try url("https://maps.app.goo.gl/AbC")))
    }

    @Test("The web view stays on Google")
    func allows() throws {
        for own in ["https://maps.google.com/?daddr=A", "https://consent.google.com/ml?gl=DE", "https://www.google.de/maps",
                    "https://google.com/maps", "https://maps.app.goo.gl/AbC", "https://goo.gl/maps/AbC", "about:blank"] {
            #expect(GoogleRouteAddress.allows(try url(own)), "\(own)")
        }
        for other in ["http://www.google.com/maps", "https://example.org/", "https://google.com.example.org/",
                      "https://notgoogle.com/", "https://g.co/privacytools", "https://www.google.com:8443/maps",
                      "comgooglemaps://?daddr=A", "itms-apps://apps.apple.com/app/id1"] {
            #expect(!GoogleRouteAddress.allows(try url(other)), "\(other)")
        }
    }
}

/// How a shared link gets from the share extension to the app.
@Suite("Route link drop")
struct RouteLinkDropTests {
    private let link = URL(string: "https://maps.app.goo.gl/AbCdEf123")!
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    /// Defaults of its own for each test, empty at the start.
    private func store(on: Bool) throws -> (UserDefaults, RouteLinkDrop) {
        let name = "route-link-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        if on { defaults.set(true, forKey: RouteLinkDrop.switchKey) }
        return (defaults, RouteLinkDrop(defaults: defaults))
    }

    @Test("Off unless switched on: nothing is kept")
    func off() throws {
        let (_, drop) = try store(on: false)
        #expect(!drop.isOn)
        #expect(!drop.offer(link, now: now))
        #expect(drop.take(now: now) == nil)
    }

    @Test("On: a Google Maps link is kept and taken once")
    func once() throws {
        let (_, drop) = try store(on: true)
        #expect(drop.offer(link, now: now))
        #expect(drop.take(now: now.addingTimeInterval(30)) == link)
        #expect(drop.take(now: now.addingTimeInterval(31)) == nil)
    }

    @Test("Other links are not kept")
    func otherLinks() throws {
        let (_, drop) = try store(on: true)
        #expect(!drop.offer(URL(string: "https://www.komoot.com/tour/1")!, now: now))
        #expect(!drop.offer(URL(string: "https://example.org/maps")!, now: now))
        #expect(drop.take(now: now) == nil)
    }

    @Test("A link is forgotten after an hour")
    func stale() throws {
        let (_, drop) = try store(on: true)
        drop.offer(link, now: now)
        #expect(drop.take(now: now.addingTimeInterval(RouteLinkDrop.lifetime + 1)) == nil)
        #expect(drop.take(now: now) == nil)
    }

    @Test("Switched off meanwhile, a waiting link is gone")
    func switchedOff() throws {
        let (defaults, drop) = try store(on: true)
        drop.offer(link, now: now)
        drop.switchOff()
        #expect(!drop.isOn)
        defaults.set(true, forKey: RouteLinkDrop.switchKey)
        #expect(drop.take(now: now) == nil)
    }
}
