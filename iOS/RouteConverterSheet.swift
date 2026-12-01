import SwiftUI
import UIKit
import WattspurCore
import WebKit

/// A shared Google Maps link to convert (B-404).
struct RouteConverterRequest: Identifiable {
    let id = UUID()
    let link: URL
}

/// The test switch “Google routes via mapstogpx.com” (B-404): the page of the converter inside the app.
/// The link waits on the clipboard and the user operates the page: Wattspur fills in nothing, runs no
/// script there and sends no request of its own (`RouteConverter`). The GPX file the page offers is
/// handed to `onFile`, which imports it like any other file. The web view keeps no website data.
struct RouteConverterSheet: View {
    let request: RouteConverterRequest
    let converter: RouteConverter
    let onFile: (URL) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("The link is copied. Paste it on the page and start the conversion. If you do not see the button, swipe sideways.")
                        .font(.subheadline)
                    Text("The page belongs to mapstogpx.com, not to Wattspur. It receives the link when you paste it and may show ads.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button("Copy Link Again", systemImage: "doc.on.doc", action: copyLink)
                        .font(.subheadline)
                    if let problem {
                        Label(problem, systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                Divider()
                ConverterWebView(converter: converter, onFile: onFile) { problem = $0 }
            }
            .navigationTitle("Route Converter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        // A swipe on the page must not close it with the converted route half done.
        .interactiveDismissDisabled()
        .onAppear(perform: copyLink)
    }

    private func copyLink() {
        UIPasteboard.general.string = request.link.absoluteString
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
            let error = error as NSError
            // A load that becomes a download ends as “frame load interrupted” (V-28); a load the
            // rules refused or a newer one replaced ends as cancelled. Neither is a problem.
            if error.domain == "WebKitErrorDomain" && error.code == 102 { return }
            if error.domain == NSURLErrorDomain && error.code == NSURLErrorCancelled { return }
            onProblem(String(localized: "The page could not be loaded."))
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
