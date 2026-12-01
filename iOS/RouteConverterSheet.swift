import SwiftUI
import UIKit
import WattspurCore
import WebKit

/// A shared Google Maps link to convert (B-404).
struct RouteConverterRequest: Identifiable {
    let id = UUID()
    let link: URL
}

/// The test switch “Google routes via mapstogpx.com” (B-404), in two steps. A link without the route
/// data, as the Google Maps iPhone app shares it, is first opened at Google Maps until the address holds
/// that data (`GoogleRouteAddress`). Then the page of the converter shows: the link waits on the
/// clipboard and the user operates the page (`RouteConverter`). The GPX file it offers is handed to
/// `onFile`, which imports it like any other file. Wattspur fills in nothing on either page and runs no
/// script there, and neither web view keeps website data.
struct RouteConverterSheet: View {
    let request: RouteConverterRequest
    let converter: RouteConverter
    let onFile: (URL) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var problem: String?
    /// The link for the converter; nil while Google Maps still has to write the route into its address.
    @State private var routeLink: URL?
    /// Counts “Load Again” on the Google page.
    @State private var attempt = 0

    init(request: RouteConverterRequest, converter: RouteConverter, onFile: @escaping (URL) -> Void) {
        self.request = request
        self.converter = converter
        self.onFile = onFile
        let complete = GoogleRouteAddress.isLongForm(request.link)
        _routeLink = State(initialValue: complete ? GoogleRouteAddress.trimmed(request.link) : nil)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    if routeLink == nil {
                        googleHint
                    } else {
                        converterHint
                    }
                    if let problem {
                        Label(problem, systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                Divider()
                if routeLink == nil {
                    GoogleRouteWebView(link: request.link, attempt: attempt, onRoute: { routeLink = $0 }) { problem = $0 }
                } else {
                    ConverterWebView(converter: converter, onFile: onFile) { problem = $0 }
                }
            }
            .navigationTitle(routeLink == nil ? Text(verbatim: "Google Maps") : Text("Route Converter"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        // A swipe on the page must not close it with the converted route half done.
        .interactiveDismissDisabled()
        .onChange(of: routeLink, initial: true) {
            problem = nil
            copyLink()
        }
    }

    @ViewBuilder private var googleHint: some View {
        Text("Wattspur first opens your link at Google Maps to get the route details. If Google asks about cookies, choose for yourself. The converter follows as soon as the route shows.")
            .font(.subheadline)
        Text("The page belongs to Google. It receives your link, and so your route.")
            .font(.footnote)
            .foregroundStyle(.secondary)
        HStack {
            Button("Load Again", systemImage: "arrow.clockwise") { attempt += 1 }
            Spacer()
            Button("Skip to Converter") { routeLink = request.link }
        }
        .font(.subheadline)
    }

    @ViewBuilder private var converterHint: some View {
        Text("The link is copied. Paste it on the page and start the conversion. If you do not see the button, swipe sideways.")
            .font(.subheadline)
        Text("The page belongs to mapstogpx.com, not to Wattspur. It receives the link when you paste it and may show ads.")
            .font(.footnote)
            .foregroundStyle(.secondary)
        Button("Copy Link Again", systemImage: "doc.on.doc", action: copyLink)
            .font(.subheadline)
    }

    private func copyLink() {
        guard let routeLink else { return }
        UIPasteboard.general.string = routeLink.absoluteString
    }
}

/// What to say when a page did not load; nil when that is no problem. A load that becomes a download
/// ends as “frame load interrupted” (V-28), as does one the rules refused; a load a newer one replaced
/// ends as cancelled.
private func loadProblem(_ error: any Error) -> String? {
    let error = error as NSError
    if error.domain == "WebKitErrorDomain" && error.code == 102 { return nil }
    if error.domain == NSURLErrorDomain && error.code == NSURLErrorCancelled { return nil }
    return String(localized: "The page could not be loaded.")
}

/// The web view of the step at Google Maps. It asks for the desktop version, since only that writes the
/// route data into the address, and hands that address to `onRoute` once it has stopped changing.
private struct GoogleRouteWebView: UIViewRepresentable {
    let link: URL
    let attempt: Int
    let onRoute: (URL) -> Void
    let onProblem: (String?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.defaultWebpagePreferences.preferredContentMode = .desktop
        let view = WKWebView(frame: .zero, configuration: configuration)
        context.coordinator.attempt = attempt
        update(context.coordinator)
        view.navigationDelegate = context.coordinator
        context.coordinator.watch(view)
        load(view)
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        update(context.coordinator)
        // “Load Again” keeps the web view, so the cookie answer stays and Google does not ask twice.
        guard context.coordinator.attempt != attempt else { return }
        context.coordinator.attempt = attempt
        load(view)
    }

    static func dismantleUIView(_ view: WKWebView, coordinator: Coordinator) {
        coordinator.stop()
    }

    private func load(_ view: WKWebView) {
        view.load(URLRequest(url: GoogleRouteAddress.start(for: link)))
    }

    private func update(_ coordinator: Coordinator) {
        coordinator.onRoute = onRoute
        coordinator.onProblem = onProblem
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var onRoute: (URL) -> Void = { _ in }
        var onProblem: (String?) -> Void = { _ in }
        var attempt = 0
        private var observation: NSKeyValueObservation?
        /// Waits for the address to stop changing.
        private var settling: Task<Void, Never>?

        /// Google Maps rewrites its address without loading a page, which only observing it shows.
        func watch(_ view: WKWebView) {
            observation = view.observe(\.url) { [weak self] view, _ in
                MainActor.assumeIsolated { self?.addressChanged(view.url) }
            }
        }

        func stop() {
            observation = nil
            settling?.cancel()
        }

        private func addressChanged(_ url: URL?) {
            settling?.cancel()
            guard let url, GoogleRouteAddress.isLongForm(url) else { return }
            settling = Task { [weak self] in
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                self?.onRoute(GoogleRouteAddress.trimmed(url))
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
            guard let url = action.request.url, !action.shouldPerformDownload else { return .cancel }
            // Frames inside the page are the page's own affair.
            if let frame = action.targetFrame, !frame.isMainFrame { return .allow }
            return GoogleRouteAddress.allows(url) ? .allow : .cancel
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            onProblem(nil)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
            onProblem(loadProblem(error))
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
            onProblem(loadProblem(error))
        }
    }
}

/// The web view of the converter.
private struct ConverterWebView: UIViewRepresentable {
    let converter: RouteConverter
    let onFile: (URL) -> Void
    let onProblem: (String?) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let view = WKWebView(frame: .zero, configuration: configuration)
        update(context.coordinator)
        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator
        view.load(URLRequest(url: converter.page))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        update(context.coordinator)
    }

    private func update(_ coordinator: Coordinator) {
        coordinator.converter = converter
        coordinator.onFile = onFile
        coordinator.onProblem = onProblem
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
        var converter = RouteConverter.mapstogpx
        var onFile: (URL) -> Void = { _ in }
        var onProblem: (String?) -> Void = { _ in }
        /// Where each running download goes.
        private var targets: [ObjectIdentifier: URL] = [:]

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
            guard let url = action.request.url else { return .cancel }
            // Frames inside the page are the page's own affair; a file from them still has to be the converter's.
            if let frame = action.targetFrame, !frame.isMainFrame, !action.shouldPerformDownload { return .allow }
            let tapped = action.navigationType == .linkActivated || action.navigationType == .formSubmitted
            switch converter.step(to: url, tapped: tapped, download: action.shouldPerformDownload) {
            case .show: return .allow
            case .download: return .download
            case .openOutside:
                _ = await UIApplication.shared.open(url)
                return .cancel
            case .block: return .cancel
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
            guard let url = response.response.url else { return .cancel }
            let disposition = (response.response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Disposition")
            let step = converter.step(forAnswerFrom: url, disposition: disposition, canShow: response.canShowMIMEType)
            return switch step {
            case .show: .allow
            case .download: .download
            case .openOutside, .block: .cancel
            }
        }

        func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
            download.delegate = self
        }

        func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
            download.delegate = self
        }

        /// A link that asks for a new window: the converter's own opens here; others were already
        /// opened outside or refused above.
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = action.request.url, converter.owns(url) { webView.load(action.request) }
            return nil
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            onProblem(nil)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
            report(error)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
            report(error)
        }

        private func report(_ error: any Error) {
            if let problem = loadProblem(error) { onProblem(problem) }
        }

        // MARK: Download

        func download(_ download: WKDownload, decideDestinationUsing response: URLResponse,
                      suggestedFilename: String) async -> URL? {
            guard response.expectedContentLength <= Int64(RouteConverter.maxFileSize) else {
                onProblem(String(localized: "The page sent no GPX file."))
                return nil
            }
            let folder = FileManager.default.temporaryDirectory.appending(path: "Converter-\(UUID().uuidString)",
                                                                          directoryHint: .isDirectory)
            do {
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            } catch {
                onProblem(error.localizedDescription)
                return nil
            }
            let target = folder.appending(path: SharedItem.fileName(suggestedName: suggestedFilename, fileExtension: "gpx"))
            targets[ObjectIdentifier(download)] = target
            return target
        }

        func downloadDidFinish(_ download: WKDownload) {
            guard let file = targets.removeValue(forKey: ObjectIdentifier(download)) else { return }
            let size = (try? file.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            let handle = try? FileHandle(forReadingFrom: file)
            let head = (try? handle?.read(upToCount: RouteConverter.sniffLength)) ?? Data()
            try? handle?.close()
            guard RouteConverter.isGPXFile(head: head, size: size) else {
                try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
                onProblem(String(localized: "The page sent no GPX file."))
                return
            }
            onFile(file)
        }

        func download(_ download: WKDownload, didFailWithError error: any Error, resumeData: Data?) {
            if let file = targets.removeValue(forKey: ObjectIdentifier(download)) {
                try? FileManager.default.removeItem(at: file.deletingLastPathComponent())
            }
            onProblem(error.localizedDescription)
        }
    }
}
