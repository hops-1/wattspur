import CoreData
import CoreTransferable
import UniformTypeIdentifiers
import Foundation
import Observation
import SwiftData
import WattspurCore
import WattspurKit

/// The rides the iPhone shows, from its own store (B-216, `PhoneDatabase`), with or without iCloud.
/// It gives them as `RideExchange` values, so the views stay the same as when they showed the Mac's
/// state from a folder (iOS 0.2 to 0.5, ended with 0.6, B-263). Recordings become rides and rides
/// can go to the trash (B-217).
///
/// What a screen shows is read from the store in `reload()` and kept as values. A view's body must
/// never fetch from the store (B-369): every fetch hands out new model objects, SwiftUI keeps
/// watching each of them until the state changes, and a body drawn again with every GPS position
/// took a whole core and a gigabyte that way (bike tour of 22.11.2026).
@MainActor @Observable
final class PhoneLibrary {
    /// The last state read from the store; `nil` before the first reading and when the store did not open.
    private(set) var state: RideExchange.Library?
    /// What went wrong when reading last.
    private(set) var problem: String?
    /// Routes loaded in this session, by file name.
    private var routes: [String: RideExchange.Route] = [:]

    /// The iPhone's own store; `nil` only when it did not open (B-264), then `LibraryErrorView` shows.
    let database: PhoneDatabase?
    /// With or without iCloud.
    let mode: PhoneDatabase.Mode
    /// Last sync and problems in iCloud mode (B-220); `nil` otherwise.
    private(set) var syncMonitor: SyncMonitor?
    /// The trash of the store (B-217), newest first.
    private(set) var trash: [PhoneDatabase.TrashedRide] = []
    /// The rider for the head of “More” (B-298); `nil` before there is one.
    private(set) var rider: RiderDetails?

    init(database: PhoneDatabase?, mode: PhoneDatabase.Mode = .local) {
        self.database = database
        self.mode = mode
        // The rides of the Mac's state from iOS 0.2 to 0.5; not read since 0.6 (B-263).
        try? FileManager.default.removeItem(at: .applicationSupportDirectory.appending(path: "Stand vom Mac"))
        guard let database else { return }
        reader = LibraryReader(modelContainer: database.container)
        reload()
        if mode == .iCloud {
            watchICloud()
            startSyncMerge()
            syncMonitor = SyncMonitor.forLibrary()
            syncMonitor?.start()
        }
    }

    /// Reads the store again (at launch, when the app comes back, on pull to refresh); while a ride
    /// is recorded only after it (B-380).
    func refresh() async {
        syncMonitor?.refreshAccount()
        if reloadHold.request() { await reloadInBackground() }
    }

    /// No reading of the whole store while a ride is recorded (B-380): it runs on the main thread,
    /// and with the camera open it took more than 10 seconds, so iOS ended the app.
    private var reloadHold = ReloadHold()

    /// Set by the app while a ride is recorded; at the end the reading that waited runs.
    func holdReloads(_ holding: Bool) {
        if reloadHold.set(holding: holding) { startBackgroundReload() }
    }

    /// "New paths" of a ride (B-422), worked out only when the map asks for it and never while a ride
    /// is recorded; `nil` without a route.
    func newPaths(for ride: RideExchange.Ride) async -> NewPaths.Result? {
        guard let database, let reader, !reloadHold.isHolding else { return nil }
        // Rides stored before the current overview route get it first, or their roads would count as new.
        await database.library.prepareOverviewRoutes()
        if database.context.hasChanges { _ = LibrarySave.save(database.context) }
        return try? await reader.newPaths(rideID: ride.id)
    }

    /// The route of a ride, from this session or the store.
    func route(for ride: RideExchange.Ride) async -> RideExchange.Route? {
        guard let file = ride.routeFile else { return nil }
        if let route = routes[file] { return route }
        let route = database?.route(forRideID: ride.id)
        routes[file] = route
        return route
    }

    // MARK: - Database (B-216, B-217)

    /// The values of a device for the editor (B-290).
    func deviceDraft(id: UUID) -> BikeDraft? { database?.deviceDraft(id: id) }

    /// Adds or changes a device (B-290); iCloud brings it to the Mac.
    func saveDevice(_ draft: BikeDraft, id: UUID?) {
        database?.saveDevice(draft, id: id)
        reload()
    }

    /// Archives a device or brings it back; the last open one stays.
    func setArchived(_ archived: Bool, deviceID: UUID) {
        try? database?.setArchived(archived, deviceID: deviceID)
        reload()
    }

    /// Not the last device that is not archived.
    func canArchive(deviceID: UUID) -> Bool {
        (state?.bikes ?? []).contains { !$0.isArchived && $0.id != deviceID }
    }

    /// Deletes an archived device without rides in the list (B-322); over iCloud also on the Mac.
    func deleteDevice(id: UUID) {
        try? database?.deleteDevice(id: id)
        reload()
    }

    /// The rides in the list that keep a device from being deleted (B-322).
    func listedRideCount(deviceID: UUID) -> Int { listedRideCounts[deviceID] ?? 0 }
    private var listedRideCounts: [UUID: Int] = [:]

    /// The device for the next recording (B-286): the last one, else the active bike; always one of
    /// the sport in the capsule (B-324).
    var nextRecordingDevice: RecordingDevice {
        let stored = UserDefaults.standard.string(forKey: PhoneSettingsKey.shownSport).flatMap(Sport.init(rawValue:)) ?? .cycling
        return nextRecordingDevice(in: shownSport(stored))
    }

    /// The device “Navigate” starts a tour with (B-375).
    func navigationDevice(for kind: BikeKind) -> RecordingDevice {
        let bikes = state?.bikes ?? []
        // The newest ride of the tour's kind: for a vehicle only rides with one of that kind.
        let lastRide = state?.only(kind.sport).rides
            .compactMap { ride -> (Date, RecordingDevice)? in
                let bike = bikes.first { $0.id == ride.bikeID }
                let rideKind = BikeKind.of(device: bike?.kind, ride: ride.kind)
                guard kind.sport != .vehicle || rideKind == kind else { return nil }
                return (ride.startDate, RecordingDevice(bikeID: bike?.id, kind: rideKind))
            }
            .max { $0.0 < $1.0 }?.1
        return RecordingDevice.navigating(kind, last: RecordingChoice.last, lastOfSport: RecordingChoice.last(of: kind.sport),
                                          lastRide: lastRide, devices: bikes, activeID: activeDeviceID)
    }

    /// The device for the next recording in a sport (B-324).
    func nextRecordingDevice(in sport: Sport) -> RecordingDevice {
        RecordingChoice.next(for: sport, devices: state?.bikes ?? [], activeID: activeDeviceID,
                                    lastRideDeviceID: state?.only(sport).lastRide?.bikeID)
    }

    /// The active device, read on every reload.
    private var activeDeviceID: UUID?

    /// Saves the profile edited on the iPhone (B-299); iCloud brings it to the Mac.
    func updateRider(_ details: RiderDetails) {
        database?.updateRider(details)
        reload()
    }

    /// The listed rides as plain values for the analysis and the highlights (B-295, B-228), read on
    /// every reload.
    private(set) var statsRides: [PhoneDatabase.StatsRide] = []

    /// The compared rides on the iPad (B-296), oldest first, with figures, charts and routes.
    func comparedRides(_ ids: Set<UUID>) -> [PhoneDatabase.ComparedRide] { database?.comparedRides(ids) ?? [] }

    /// The rides the averages of a comparison come from.
    func comparisonBaseline(for ids: Set<UUID>) -> [ComparisonFigures] {
        _ = state
        return database?.comparisonBaseline(for: ids) ?? []
    }

    func mergePreview(_ ids: Set<UUID>) -> Result<RideMerge.Result, RideMerge.MergeError> {
        database?.mergePreview(ids) ?? .failure(.tooFewRides)
    }

    /// The rides merged from others (B-335), read on every reload.
    private(set) var mergedRideIDs: Set<UUID> = []

    /// How many rides were merged into this one (B-335); 0 when it is not merged.
    func partCount(of ride: RideExchange.Ride) -> Int {
        partCounts[ride.id] ?? 0
    }
    private var partCounts: [UUID: Int] = [:]

    /// Splits a merged ride into its original rides (B-335), as on the Mac.
    func split(_ ride: RideExchange.Ride) {
        LibraryWriteHold.writing { database?.split(rideID: ride.id) }
        reload()
    }

    func mergeName(_ ids: Set<UUID>) -> String { database?.mergeName(ids) ?? "" }

    /// Merges the rides into one (B-296); the new ride's id, `nil` when it did not work.
    func merge(_ ids: Set<UUID>, name: String) -> UUID? {
        let id = LibraryWriteHold.writing { try? database?.merge(ids, name: name) }
        reload()
        return id
    }

    /// The goals for the highlights (B-295), in the Mac's order, read on every reload.
    private(set) var goals: [PhoneDatabase.GoalValue] = []

    /// Combinations of period and metric that have no goal yet, read on every reload.
    private(set) var freeGoalCombinations: [(period: GoalPeriod, metric: GoalMetric)] = []

    func addGoal(metric: GoalMetric, period: GoalPeriod, target: Double) {
        database?.addGoal(metric: metric, period: period, target: target)
        reload()
    }

    func updateGoal(id: UUID, metric: GoalMetric, period: GoalPeriod, target: Double) {
        database?.updateGoal(id: id, metric: metric, period: period, target: target)
        reload()
    }

    func deleteGoal(id: UUID) {
        database?.deleteGoal(id: id)
        reload()
    }

    /// Reads the library with its own context, off the main thread (B-381).
    private var reader: LibraryReader?
    /// Counts the readings, so an older one that finishes late does not overwrite a newer one.
    private var readingNumber = 0
    /// The running reading off the main thread.
    private var backgroundReading: Task<Void, Never>?

    /// Reads the library again at once, after the rider's own change: the screen that made it
    /// shows the result right away (a merged ride, a saved recording). Once per change, one reading.
    private func reload() {
        guard let database else { return }
        reloadHold.didReload()
        backgroundReading?.cancel()
        readingNumber += 1
        apply(Result { try LibraryReading.read(in: database.context, generator: Self.generator) })
    }

    /// Reads the library again off the main thread (B-381), for what iCloud, the sync merge or the
    /// return of the app ask for: the main thread only takes the finished values. A newer reading
    /// replaces one still running.
    private func startBackgroundReload() {
        backgroundReading?.cancel()
        backgroundReading = Task { [weak self] in await self?.reloadInBackground() }
    }

    private func reloadInBackground() async {
        guard let database, let reader else { return }
        reloadHold.didReload()
        // The reader sees only what is saved.
        if database.context.hasChanges { _ = LibrarySave.save(database.context) }
        readingNumber += 1
        let number = readingNumber
        let result: Result<LibraryReading, any Error>
        do {
            result = .success(try await reader.read(generator: Self.generator))
        } catch {
            result = .failure(error)
        }
        guard !Task.isCancelled, number == readingNumber else { return }
        apply(result)
    }

    private static let generator = "Wattspur iOS"

    /// Takes a reading over in one step.
    private func apply(_ result: Result<LibraryReading, any Error>) {
        switch result {
        case .success(let reading):
            state = reading.state
            problem = nil
            trash = reading.trash
            mergedRideIDs = reading.mergedRideIDs
            partCounts = reading.partCounts
            rider = reading.rider
            // Read here, never while a screen draws (B-369).
            statsRides = reading.statsRides
            goals = reading.goals
            freeGoalCombinations = reading.freeGoalCombinations.map { (period: $0.period, metric: $0.metric) }
            activeDeviceID = reading.activeDeviceID
            listedRideCounts = reading.listedRideCounts
            plannedTours = reading.plannedTours
            trashedTours = reading.trashedTours
            RecordingChoice.cache(devices: reading.state.bikes)
        case .failure(let error):
            problem = error.localizedDescription
        }
    }

    /// The pending reload after changes from iCloud.
    private var pendingReload: Task<Void, Never>?

    /// Reloads when iCloud brought changes from the Mac (B-216). CloudKit imports in batches, and the
    /// links between rides (merged parts) can come a moment after the rides, so the list waits until
    /// the changes have been quiet for a second instead of drawing every half state.
    /// Only changes from outside count (R-64): the store's remote changes and the end of an import.
    /// This iPhone's own uploads (exports) and the start of events change nothing to show.
    private func watchICloud() {
        iCloudWatching.append(Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange).map({ _ in () }) {
                self?.scheduleReload()
            }
        })
        iCloudWatching.append(Task { [weak self] in
            let importsEnded = NotificationCenter.default.notifications(named: NSPersistentCloudKitContainer.eventChangedNotification)
                .compactMap { note -> Bool? in
                    guard let event = note.userInfo?[NSPersistentCloudKitContainer.eventNotificationUserInfoKey]
                        as? NSPersistentCloudKitContainer.Event else { return nil }
                    return event.type == .import && event.endDate != nil ? true : nil
                }
            for await _ in importsEnded {
                self?.scheduleReload()
            }
        })
    }

    private var iCloudWatching: [Task<Void, Never>] = []

    /// Stops watching iCloud when the app switches to the other way (B-218).
    func close() {
        iCloudWatching.forEach { $0.cancel() }
        iCloudWatching = []
        pendingReload?.cancel()
        syncMerge?.stop()
        syncMonitor?.stop()
    }

    /// Merges the rider and "My eBike" this iPhone made with those from the Mac (B-216).
    private var syncMerge: SyncMergeWatcher?

    private func startSyncMerge() {
        guard let database else { return }
        let watcher = SyncMergeWatcher(library: database.library)
        watcher.onMerge = { [weak self] _ in
            guard let self, self.reloadHold.request() else { return }
            self.startBackgroundReload()
        }
        watcher.start()
        syncMerge = watcher
    }

    private func scheduleReload() {
        pendingReload?.cancel()
        pendingReload = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled, let self, self.reloadHold.request() else { return }
            await self.reloadInBackground()
        }
    }

    /// Makes a finished recording a ride (B-216): the GPX goes through the Kit's import, as on the Mac.
    /// Returns the id of the new ride, or that of the ride it duplicates.
    @discardableResult
    func saveRecording(gpx: Data, fileName: String, plannedRouteID: UUID? = nil) throws -> UUID {
        guard let database else { throw CocoaError(.featureUnsupported) }
        defer { reload() }
        // Held, so iOS does not suspend the app while the store writes (B-366).
        let result = LibraryWriteHold.writing {
            database.saveRecording(gpx: gpx, fileName: fileName, plannedRouteID: plannedRouteID)
        }
        switch result.outcome {
        case .imported(let id), .attached(let id), .duplicate(let id), .fitForGPX(let id): return id
        // Recordings are imported as rides (B-372); a tour would be a mistake.
        case .unsupported, .plannedTour, .plannedTourDuplicate: throw CocoaError(.fileReadCorruptFile)
        case .failed(let error): throw error
        }
    }

    /// Whether a ride can be shared as GPX: one with GPS.
    func canShare(_ ride: RideExchange.Ride) -> Bool {
        database != nil && ride.routeFile != nil
    }

    /// The ride as GPX for the share sheet, built only when the user shares.
    func sharedGPX(for ride: RideExchange.Ride) -> SharedGPX {
        SharedGPX(fileName: GPXWriter.fileName(ride.name)) { [weak self] in
            guard let file = self?.database?.gpx(forRideID: ride.id, note: { String(localized: "Vehicle: \($0)") }) else {
                throw CocoaError(.fileNoSuchFile)
            }
            return file.data
        }
    }

    /// The measurements of a ride for the charts (B-241), from the iPhone's own store: speed, power,
    /// cadence, heart rate and altitude, averaged like on the Mac. Empty for the sample ride.
    func chartPoints(for ride: RideExchange.Ride, axis: ChartAxis = .distance) -> [ChartPoint] {
        database?.chartPoints(forRideID: ride.id, axis: axis) ?? []
    }

    /// Lean, acceleration and sprint and the track by lean angle (B-246); `nil` for the sample
    /// ride and for rides without motion values.
    func motion(for ride: RideExchange.Ride)
        -> (figures: RideMotion, lean: [RideMotion.LeanStretch], surface: [RideMotion.SurfaceStretch])? {
        database?.motion(forRideID: ride.id)
    }

    /// Charts, track and motion of a ride from one reading of its time series (R-33); empty for the
    /// sample ride.
    func detail(for ride: RideExchange.Ride) -> PhoneDatabase.Detail {
        database?.detail(forRideID: ride.id) ?? PhoneDatabase.Detail()
    }

    /// The time series of a ride, to show the spot under the finger on the chart on the map (B-221).
    /// Empty for the sample ride.
    func track(for ride: RideExchange.Ride) -> RideTrack {
        database?.track(forRideID: ride.id) ?? RideTrack(samples: [])
    }

    /// Reads the store again after a file was imported with “Open with” (B-071).
    func reloadAfterImport() {
        reload()
    }

    #if DEBUG
    /// For trying the charts in the simulator: the anonymized sample ride (V-05) as a real ride of the
    /// store, with speed, power, cadence and elevation. Debug builds only, started with
    /// `-WattspurDemoRide YES`; the duplicate check keeps it from coming twice.
    func importSampleRideForTesting() {
        guard let database, let url = Bundle.main.url(forResource: "SampleRide", withExtension: "fit"),
              let data = try? Data(contentsOf: url) else { return }
        database.library.importFile(data: data, fileName: "Testfahrt Beispiel.fit")
        reload()
    }

    /// For trying the map of all rides with many rides (B-227): `-WattspurDemoRides 300` adds that many
    /// copies of the sample ride, one week apart and shifted a little, so the heat map has places
    /// ridden often and seldom. Debug builds only; copies already there are skipped as duplicates.
    func importDemoCopiesForTesting(_ count: Int) {
        guard count > 0, let database, let url = Bundle.main.url(forResource: "SampleRide", withExtension: "fit"),
              let data = try? Data(contentsOf: url) else { return }
        for week in 1...count {
            let shift = Double(week % 7) * 0.004
            guard let copy = try? FITAnonymizer(latitudeOffset: shift, longitudeOffset: Double(week % 5) * 0.006,
                                                trimDistance: 0, weeks: -week).anonymize(data) else { continue }
            database.library.importFile(data: copy, fileName: "Demo \(week).fit")
        }
        reload()
    }

    /// For the App Store screenshots (B-315): `-WattspurDemoRecent 12` adds that many copies of the
    /// sample ride up to today, three days apart and shifted a little, so the overview, the widget and
    /// the map show recent rides. Debug builds only; copies already there are skipped as duplicates.
    func importRecentDemoRidesForTesting(_ count: Int) {
        guard count > 0, let database, let url = Bundle.main.url(forResource: "SampleRide", withExtension: "fit"),
              let data = try? Data(contentsOf: url), let sample = SampleRide.load() else { return }
        // Whole days from the sample ride to now: the newest copy ended before now (rides are
        // shorter than four hours) and started at most a day and four hours ago.
        let daysBack = Int((Date.now.timeIntervalSince(sample.ride.startDate) - 4 * 3600) / 86_400)
        // Names a rider would give, in the language of the screenshot; the file name becomes the name.
        let names = Locale.preferredLanguages.first?.hasPrefix("de") == true
            ? ["Feierabendrunde", "Zum Stausee", "Waldrunde", "Über den Pass", "Sonntagstour", "Zur Arbeit", "Bäckerrunde"]
            : ["After-Work Loop", "To the Lake", "Forest Loop", "Over the Pass", "Sunday Ride", "Commute", "Bakery Run"]
        for index in 0..<count {
            // A few metres apart, as when the same loop is ridden again.
            guard let copy = try? FITAnonymizer(latitudeOffset: Double(index % 7) * 0.00015,
                                                longitudeOffset: Double(index % 5) * 0.0002,
                                                trimDistance: 0, days: daysBack - 3 * index).anonymize(data) else { continue }
            database.library.importFile(data: copy, fileName: "\(names[index % names.count]).fit")
        }
        reload()
    }

    /// For trying the tab “Tours” (B-373): `-WattspurDemoTours 5` adds that many invented planned tours,
    /// loops and one-way lines with made-up heights in an invented place, some from “komoot”. With
    /// `-WattspurDemoCar YES` two of three are car and motorcycle tours (B-398). Debug builds only;
    /// tours already there are skipped as duplicates.
    func importDemoToursForTesting(_ count: Int) {
        guard count > 0, let database else { return }
        let german = Locale.preferredLanguages.first?.hasPrefix("de") == true
        let names = german
            ? ["Seenrunde", "Über die Höhe", "Zum Aussichtsturm", "Flusstal hinab", "Große Hügelrunde", "Zum Bäcker"]
            : ["Lakes Loop", "Over the Ridge", "To the Lookout", "Down the River Valley", "Big Hill Loop", "To the Bakery"]
        for index in 0..<count {
            let loop = index % 2 == 0
            let points = 240 + index * 60
            let size = 0.04 + Double(index % 4) * 0.025
            // Invented, far from any ride of the library: a wobbly circle, or a curved line.
            let centre = (lat: 46.30 + Double(index % 3) * 0.12, lon: 10.20 + Double(index / 3) * 0.15)
            let body = (0..<points).map { i -> String in
                let t = Double(i) / Double(points - 1)
                let lat, lon: Double
                if loop {
                    let angle = t * 2 * .pi
                    let wobble = 1 + 0.18 * sin(angle * Double(3 + index))
                    lat = centre.lat + size * wobble * sin(angle)
                    lon = centre.lon + size * 1.4 * wobble * cos(angle)
                } else {
                    lat = centre.lat + size * 1.6 * t
                    lon = centre.lon + size * 1.2 * sin(t * .pi * 1.3)
                }
                let height = 420 + 180 * sin(t * .pi * Double(1 + index % 3)) + 40 * sin(t * 37)
                return "<trkpt lat=\"\(lat)\" lon=\"\(lon)\"><ele>\(Int(height))</ele></trkpt>"
            }.joined()
            let creator = index % 3 == 2 ? "Planer" : "https://www.komoot.de"
            let gpx = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><gpx version=\"1.1\" creator=\"\(creator)\" xmlns=\"http://www.topografix.com/GPX/1/1\">"
                + "<trk><name>\(names[index % names.count])</name><trkseg>\(body)</trkseg></trk></gpx>"
            let kind: BikeKind? = UserDefaults.standard.bool(forKey: "WattspurDemoCar")
                ? [nil, .car, .motorcycle][index % 3] : nil
            database.library.importFile(data: Data(gpx.utf8), fileName: "Demo-Tour \(index + 1).gpx", as: .plannedTour,
                                        tourKind: kind)
        }
        reload()
    }

    /// For trying the sport menu (B-289): `-WattspurDemoCar YES` adds a car and puts every third ride
    /// in it, the newest first. Debug builds only.
    func addDemoCarForTesting() {
        guard let database else { return }
        let library = database.library
        library.prepareBikes()
        // Once only: a second launch with the switch keeps the car it made before.
        let bikes = (try? library.context.fetch(FetchDescriptor<Bike>())) ?? []
        guard !bikes.contains(where: { $0.name == "Demo car" }) else { return }
        let car = library.makeBike(name: "Demo car", kind: .car, color: .teal)
        let rides = ((try? library.context.fetch(FetchDescriptor<Ride>())) ?? []).sorted { $0.startDate > $1.startDate }
        _ = library.assign(rides.enumerated().filter { $0.offset % 3 == 0 }.map(\.element), to: car)
        reload()
    }
    #endif

    /// The rides for the map of all rides (B-227), filtered like on the Mac; empty without the store.
    func mapOverview(filter: MapFilter) -> MapOverview {
        database?.mapOverview(filter: filter) ?? MapOverview(rides: [])
    }

    /// Renames a ride and changes its bike (B-240); over iCloud the Mac gets both.
    func edit(_ ride: RideExchange.Ride, name: String, bikeID: UUID?) {
        guard LibraryWriteHold.writing({ database?.edit(rideID: ride.id, name: name, bikeID: bikeID) }) == true else { return }
        reload()
    }

    func moveToTrash(_ ride: RideExchange.Ride) {
        LibraryWriteHold.writing { database?.moveToTrash(rideID: ride.id) }
        reload()
    }

    func restore(_ ride: RideExchange.Ride) {
        LibraryWriteHold.writing { database?.restore(rideID: ride.id) }
        reload()
    }

    func deletePermanently(_ ride: RideExchange.Ride) {
        LibraryWriteHold.writing { database?.deletePermanently(rideID: ride.id) }
        routes[ride.id.uuidString] = nil
        reload()
    }

    // MARK: - Planned tours (B-373)

    /// Planned tours outside the trash, newest first, read on every reload.
    private(set) var plannedTours: [PlannedTourSummary] = []
    /// Planned tours in the trash, newest first, read on every reload.
    private(set) var trashedTours: [TrashedPlannedTour] = []

    /// The sports there are, planned tours included (B-398).
    var availableSports: [Sport] {
        state?.availableSports(tourSports: plannedTours.map(\.kind.sport)) ?? [.cycling]
    }

    /// The sport shown for a stored choice (`SportChoice.resolved`).
    func shownSport(_ stored: Sport) -> Sport { SportChoice.resolved(stored, available: availableSports) }

    /// A new kind for a tour (B-398). The tabs go to its sport, so it stays in sight.
    func setKind(_ kind: BikeKind, of tour: PlannedTourSummary) {
        guard LibraryWriteHold.writing({ database?.setPlannedTourKind(id: tour.id, to: kind) }) == true else { return }
        // The ways are only for a bicycle's way back (B-417).
        if kind.sport != .cycling { RoadDataStore().remove(tour.id) }
        reload()
        show(kind.sport)
    }

    /// Chooses the sport of the capsule and the sidebar.
    func show(_ sport: Sport) {
        UserDefaults.standard.set(sport.rawValue, forKey: PhoneSettingsKey.shownSport)
    }

    /// The whole line and the elevation profile of a tour, for its detail; loaded in `.task`.
    func plannedTourDetail(_ id: UUID) -> PhoneDatabase.PlannedTourDetail? {
        database?.plannedTourDetail(id: id)
    }

    /// The ride and the tour it followed, for “planned vs. ridden” (B-409); loaded in `.task`.
    func tourComparisonInput(rideID: UUID) -> TourComparisonInput? {
        database?.tourComparisonInput(rideID: rideID)
    }

    /// What the card “planned vs. ridden” of a ride reads and writes (B-411).
    var tourSource: RideTourModel.Source {
        RideTourModel.Source(
            comparisonInput: { [self] in tourComparisonInput(rideID: $0) },
            suggestionInput: { [self] in tourSuggestionInput(rideID: $0) },
            choices: { [self] in tourChoices() },
            setTour: { [self] tour, ride in setTour(tour, forRide: ride) })
    }

    /// The tour that fits a ride without one (B-411), for the offer to compare.
    func tourSuggestionInput(rideID: UUID) -> TourSuggestionInput? {
        database?.tourSuggestionInput(rideID: rideID)
    }

    /// The tours to choose from for a ride (B-411).
    func tourChoices() -> [TourChoice] { database?.tourChoices() ?? [] }

    /// Links a ride with the tour it followed, or none (B-411).
    @discardableResult
    func setTour(_ tourID: UUID?, forRide rideID: UUID) -> Bool {
        LibraryWriteHold.writing { database?.setTour(tourID, forRide: rideID) } == true
    }

    /// The rides that followed a tour, newest first (B-409).
    func rides(followingTour id: UUID) -> [RideOfTour] {
        database?.rides(followingTour: id) ?? []
    }

    func rename(_ tour: PlannedTourSummary, to name: String) {
        guard LibraryWriteHold.writing({ database?.renamePlannedTour(id: tour.id, to: name) }) == true else { return }
        reload()
    }

    func moveToTrash(_ tour: PlannedTourSummary) {
        LibraryWriteHold.writing { database?.movePlannedTourToTrash(id: tour.id) }
        RoadDataStore().remove(tour.id)
        reload()
    }

    func restore(_ tour: PlannedTourSummary) {
        LibraryWriteHold.writing { database?.restorePlannedTour(id: tour.id) }
        reload()
    }

    func deletePermanently(_ tour: PlannedTourSummary) {
        LibraryWriteHold.writing { database?.deletePlannedTourPermanently(id: tour.id) }
        RoadDataStore().remove(tour.id)
        reload()
    }

    /// The tour's GPX file for the share sheet, read only when the user shares.
    func sharedGPX(for tour: PlannedTourSummary) -> SharedGPX {
        SharedGPX(fileName: GPXWriter.fileName(tour.name)) { [weak self] in
            guard let file = self?.database?.plannedTourGPX(id: tour.id) else { throw CocoaError(.fileNoSuchFile) }
            return file.data
        }
    }
}

/// A ride as GPX in the share sheet (AirDrop to the Mac, komoot, Files). The file is written when
/// the user picks where it goes, not when the button is drawn.
struct SharedGPX: Transferable {
    static let contentType = UTType(filenameExtension: "gpx") ?? .xml

    let fileName: String
    let make: @MainActor () throws -> Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: contentType) { item in
            try await MainActor.run { try item.make() }
        }
        .suggestedFileName { $0.fileName }
    }
}
