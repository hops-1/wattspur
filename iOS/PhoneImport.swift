import CoreTransferable
import Foundation
import Observation
import UniformTypeIdentifiers
import WattspurCore
import WattspurKit

/// FIT and GPX files on the iPhone, all through the same import as on the Mac (`ImportFlow`, B-188):
/// duplicates, a Bosch FIT for a GPS recording (B-273), several Bosch parts of one tour (B-274),
/// the bike of a GPX file. They come four ways:
/// - opened with Wattspur or shared to it, one at a time (B-071);
/// - shared with “Share to Wattspur”, several at once, also as data (B-301): the share extension
///   leaves them in the App Group, and they join the folder “Import” below;
/// - chosen in the file picker, several at once, also from iCloud Drive (B-300);
/// - put into “On My iPhone › Wattspur › Import”, read when the app opens (B-300); afterwards each
///   file moves to “Importiert” or “Fehler”.
/// Many files go one by one with a progress, and a summary comes at the end.
@MainActor
@Observable
final class PhoneImport {
    /// Why nothing could happen.
    struct Notice: Identifiable {
        let id = UUID()
        var title: String
        var message: String
    }

    /// The decisions of the import.
    let flow: ImportFlow
    var notice: Notice?
    /// What the last imports did, once every question is answered (B-300).
    var summary: ImportFlow.Summary?
    /// Shows the file picker (B-300), from “Rides” and “More › iCloud & Library”.
    var choosingFiles = false
    /// Counts the imports that were about planned tours only; the app then shows “Tours” (B-395).
    private(set) var tourImports = 0
    /// Copies of the files, kept while the flow may still need them.
    private var copies: [URL] = []
    /// The last planned tour the running imports saved or found again.
    private var importedTourID: UUID?
    /// Files of the folder “Import” by their copy; they move once the copy is read.
    private var inboxFiles: [URL: URL] = [:]
    /// Files that could not even be copied; they join the summary.
    private var unreadable: [String] = []
    /// Files still marked as being read come from a run that ended while reading (S-39); checked once per start.
    private var checkedInterrupted = false

    static let fileExtensions = ImportInbox.fileExtensions
    static let contentTypes: [UTType] = [UTType(filenameExtension: "fit") ?? .data, UTType(filenameExtension: "gpx") ?? .xml]

    /// The folder “Import” and its neighbours in the app's documents, as the Files app shows them.
    static var inbox: ImportInbox { ImportInbox(base: .documentsDirectory) }

    init() {
        flow = ImportFlow()
        flow.stepsThroughFiles = true
    }

    /// Takes a file the system handed to the app (“Open with”, “Share”).
    func open(_ url: URL, library: PhoneLibrary) {
        guard Self.fileExtensions.contains(url.pathExtension.lowercased()) else { return }
        importFiles([url], library: library)
    }

    /// Files chosen in the file picker or opened with the app; several at once (B-300).
    func importFiles(_ urls: [URL], library: PhoneLibrary) {
        let copied = urls.compactMap { url -> URL? in
            let copy = copyIn(url)
            // Only once the file is safe elsewhere: removed before, a failed copy lost it (R-49).
            if copy != nil {
                Self.removeFromInbox(url)
                Self.removeDroppedCopy(url)
            }
            return copy
        }
        start(copied, library: library)
    }

    /// The files waiting in “On My iPhone › Wattspur › Import”, when the app opens (B-300), with
    /// those shared to Wattspur from another app first moved there (B-301).
    func importWaitingFiles(library: PhoneLibrary) {
        let inbox = Self.inbox
        if !checkedInterrupted {
            checkedInterrupted = true
            inbox.moveInterrupted()
        }
        if let shared = SharedImports.folder { inbox.collectShared(from: shared) }
        let waiting = inbox.waitingFiles()
        guard !waiting.isEmpty, library.database != nil else { return }
        var copied: [URL] = []
        for waitingFile in waiting {
            // Marked before it is read: if reading it crashes the app, the next start sends it to “Fehler” (S-39).
            guard let original = try? inbox.markReading(waitingFile) else {
                _ = try? inbox.moveAway(waitingFile, failed: true)
                continue
            }
            if let copy = copyIn(original) {
                inboxFiles[copy] = original
                copied.append(copy)
            } else {
                _ = try? inbox.moveAway(original, failed: true)
            }
        }
        start(copied, library: library)
    }

    private func start(_ copied: [URL], library: PhoneLibrary) {
        // Without the store (it did not open, B-264) the app shows only the way out, so this stays a guard.
        guard let database = library.database else { return }
        guard !copied.isEmpty else {
            finishIfDone(library: library)
            return
        }
        copies += copied
        flow.onImported = { [weak library] _ in library?.reloadAfterImport() }
        flow.start(copied, library: database.library) { [weak self] result, url in
            if let id = result.outcome.plannedRouteID { self?.importedTourID = id }
            self?.read(url, failed: { if case .failed = result.outcome { true } else if case .unsupported = result.outcome { true } else { false } }())
        }
    }

    /// A copy was read: its original from the folder “Import” moves on.
    private func read(_ copy: URL, failed: Bool) {
        guard let original = inboxFiles.removeValue(forKey: copy) else { return }
        _ = try? Self.inbox.moveAway(original, failed: failed)
    }

    /// The library after a decision (bike, update, new ride).
    func decided(library: PhoneLibrary) {
        library.reloadAfterImport()
        finishIfDone(library: library)
    }

    /// Once nothing runs or asks: the summary, and the copies go.
    func finishIfDone(library: PhoneLibrary) {
        guard !flow.isBusy else { return }
        library.reloadAfterImport()
        // The flow's own messages make way for the summary.
        flow.report = nil
        flow.attached = nil
        var summary = flow.takeSummary()
        summary.failedFileNames = unreadable + summary.failedFileNames
        unreadable = []
        if !summary.isEmpty { self.summary = summary }
        if summary.leadsToTours {
            // The tabs show the sport of the tour that came last, so it is in the list (B-398).
            if let tour = library.plannedTours.first(where: { $0.id == importedTourID }) { library.show(tour.kind.sport) }
            tourImports += 1
        }
        importedTourID = nil
        // Each copy has a folder of its own (`copyIn`); it goes with the copy (S-43).
        for copy in copies { try? FileManager.default.removeItem(at: copy.deletingLastPathComponent()) }
        copies = []
        // Nothing reads any more: files of “Import” never read (a dismissed question) wait there again.
        for original in inboxFiles.values { _ = try? Self.inbox.unmarkReading(original) }
        inboxFiles = [:]
    }

    // MARK: - Files

    /// A copy of our own outlives the system's inbox and needs no access rights; each in its own
    /// folder, so two files of the same name do not meet.
    private func copyIn(_ url: URL) -> URL? {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let folder = FileManager.default.temporaryDirectory.appending(path: "Opened").appending(path: UUID().uuidString)
        let copy = folder.appending(path: url.lastPathComponent)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            // Coordinated, so a file from iCloud Drive is downloaded first.
            var coordinationError: NSError?
            var copyError: Error?
            NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &coordinationError) { readable in
                do { try FileManager.default.copyItem(at: readable, to: copy) } catch { copyError = error }
            }
            if let error = coordinationError ?? copyError { throw error }
            return copy
        } catch {
            try? FileManager.default.removeItem(at: folder)
            unreadable.append(url.lastPathComponent)
            return nil
        }
    }

    /// A file shared from another app lands in Documents/Inbox; once copied it can go, so it does
    /// not show up in the Files app under “On My iPhone › Wattspur”.
    private static func removeFromInbox(_ url: URL) {
        guard url.deletingLastPathComponent().lastPathComponent == "Inbox" else { return }
        try? FileManager.default.removeItem(at: url)
    }

    /// A file dropped on the iPad was copied to `tmp/Dropped/<UUID>` (`DroppedRideFile`); once copied
    /// again it can go with its folder, so its places do not stay in `tmp` (S-43).
    private static func removeDroppedCopy(_ url: URL) {
        let dropped = FileManager.default.temporaryDirectory.appending(path: DroppedRideFile.folderName).resolvingSymlinksInPath()
        let folder = url.deletingLastPathComponent()
        guard folder.deletingLastPathComponent().resolvingSymlinksInPath().path == dropped.path else { return }
        try? FileManager.default.removeItem(at: folder)
    }
}

/// A FIT or GPX file dropped on the list of rides on the iPad (B-297), e.g. from the Files app in
/// Split View. The system's copy is gone once the drop is handled, so it is copied first; the
/// import then goes the same way as files from the file picker.
struct DroppedRideFile: Transferable {
    static let folderName = "Dropped"
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: UTType(importedAs: "com.garmin.fit")) { try keep($0.file) }
        FileRepresentation(importedContentType: UTType(importedAs: "com.topografix.gpx")) { try keep($0.file) }
    }

    private static func keep(_ file: URL) throws -> DroppedRideFile {
        let folder = FileManager.default.temporaryDirectory.appending(path: folderName).appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let copy = folder.appending(path: file.lastPathComponent)
        try FileManager.default.copyItem(at: file, to: copy)
        return DroppedRideFile(url: copy)
    }
}
