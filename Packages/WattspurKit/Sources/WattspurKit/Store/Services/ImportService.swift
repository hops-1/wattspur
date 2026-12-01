import Foundation
import SwiftData

/// Importing files, finding the same ride in another file, and keeping rides up to date
/// (B-010, B-104, B-143, B-232, IMP-02, IMP-04, NFR-17, ONB-02). Start within ±60 s or times that
/// overlap for the most part, GPS path within ±10 %, and the same simplified route (B-104): the Bosch
/// distance comes from the wheel sensor and lies about 5 % above the GPS path.
struct ImportService: LibraryService {
    let env: LibraryEnvironment
    var importers: [any RideImporter] { env.importers }
    init(_ env: LibraryEnvironment) { self.env = env }

    private var bikes: BikeService { BikeService(env) }
    private var merges: MergeService { MergeService(env) }

    /// Imports a file from disk. Handles security-scoped URLs from the open panel.
    @discardableResult
    func importFile(at url: URL, bike: Bike? = nil, detectDuplicates: Bool = true, as kind: ImportKind = .automatic,
                    tourKind: BikeKind? = nil) -> ImportResult {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            return importFile(data: data, fileName: url.lastPathComponent, bike: bike, detectDuplicates: detectDuplicates,
                              as: kind, tourKind: tourKind)
        } catch {
            return ImportResult(fileName: url.lastPathComponent, outcome: .failed(.unreadable(error.localizedDescription)))
        }
    }

    /// Imports file contents for `bike` (default: the active bike). Duplicates are skipped (IMP-02);
    /// use `update(_:with:fileName:)` to refresh one. A GPX file for a Bosch ride of the same bike is
    /// attached to it, a FIT for a GPX ride is reported as `fitForGPX` (B-143). With `detectDuplicates`
    /// off the file becomes a ride of its own ("As new ride" in the duplicate dialog); it then gets
    /// no Bosch ID, so the ID keeps belonging to the first ride.
    @discardableResult
    func importFile(data: Data, fileName: String, bike: Bike? = nil, detectDuplicates: Bool = true,
                    as kind: ImportKind = .automatic, tourKind: BikeKind? = nil) -> ImportResult {
        let ext = (fileName as NSString).pathExtension.lowercased()
        guard let importer = importers.first(where: { $0.fileExtensions.contains(ext) }) else {
            return ImportResult(fileName: fileName, outcome: .unsupported)
        }
        // A planned tour (B-372): asked for, or a GPX file that is one without asking.
        if RideSource(fileExtension: ext) == .gpx, kind.takesTour(PlannedTourReader.content(of: data)) {
            return PlannedRouteService(env).importTour(data: data, fileName: fileName, kind: tourKind)
        }

        let parsed: ParsedRide
        do {
            parsed = try importer.parse(data)
        } catch {
            return ImportResult(fileName: fileName, outcome: .failed(error))
        }

        let names = Self.parseFileName(fileName)
        // A library that cannot be read must not look empty here: the file would come in a second
        // time (B-354). It is not imported; the log and the diagnostic report have the reason.
        let duplicate: Ride?
        do {
            duplicate = detectDuplicates ? try findDuplicate(sourceIdentifier: names.sourceIdentifier, parsed: parsed) : nil
        } catch {
            return ImportResult(fileName: fileName, outcome: .failed(.libraryUnreadable(String(describing: error))))
        }
        if let existing = duplicate {
            var result = ImportResult(fileName: fileName, outcome: .duplicate(existingRideID: existing.id))
            // A ride thrown away by mistake and imported again comes back, instead of "already there"
            // for a ride nobody sees that is deleted for good after 30 days (R-44).
            let trashed = existing.mergedInto ?? existing
            if trashed.deletedAt != nil {
                RideService(env).restore(trashed)
                result.restoredFromTrash = true
            }
            // A Bosch part imported before B-274 joins its recording when its file comes again; a Bosch
            // ride over several recordings is split among them.
            let parts = RecordingPartsService(env)
            if let merged = parts.joinParts(around: existing) {
                return ImportResult(fileName: fileName, outcome: .attached(rideID: merged.id))
            }
            if let pieces = parts.splitAcrossRecordings(existing), let first = pieces.first {
                return ImportResult(fileName: fileName, outcome: .attached(rideID: first.id))
            }
            return result
        }
        // A recording of the iPhone app names its bike (B-213); it wins over the bike asked for.
        let named = parsed.suggestedBikeID.flatMap { id in bikes.bikes(includingArchived: true).first { $0.id == id } }
        // A recording without a device (B-286), e.g. a car, keeps its kind and gets no bike.
        let withoutDevice = named == nil ? parsed.suggestedKind : nil
        // A Bosch FIT names no device of the library, but its drive unit's serial number: the device of
        // the last ride with that number is its bike (B-329).
        let isFIT = RideSource(fileExtension: ext) == .fit
        let bySerial = named == nil && bike == nil && isFIT ? bikeOfSerial(parsed.deviceSerialNumber) : nil
        let known = named ?? bike ?? bySerial
        let target = withoutDevice != nil ? nil : known ?? (isFIT ? bikes.activeCyclingBike() : bikes.activeBike())
        // A guessed bike must not keep a FIT from its recording on another bike (B-329): it then looks at
        // the rides of every bicycle, and the ride found keeps its bike. A known bike keeps the
        // protection for group rides.
        let guessed = isFIT && known == nil && withoutDevice == nil
        if detectDuplicates, let similar = findSimilarRide(to: parsed, bike: guessed ? nil : target, onlyCycling: guessed) {
            switch (RideSource(fileExtension: ext), similar.source) {
            case (.gpx?, .fit?):
                guard similar.attachedSourceFormat == nil else {
                    return ImportResult(fileName: fileName, outcome: .duplicate(existingRideID: similar.id))
                }
                attach(parsed, fileName: fileName, to: similar)
                LibrarySave.save(context)
                return ImportResult(fileName: fileName, outcome: .attached(rideID: similar.id))
            case (.gpx?, .gpx?):
                return ImportResult(fileName: fileName, outcome: .duplicate(existingRideID: similar.id))
            case (.fit?, .gpx?):
                return ImportResult(fileName: fileName, outcome: .fitForGPX(existingRideID: similar.id))
            default:
                break
            }
        }

        let suggested = parsed.suggestedName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let ride = Ride(name: suggested.isEmpty ? names.title : suggested, startDate: parsed.startDate)
        ride.sourceIdentifier = detectDuplicates ? (names.sourceIdentifier ?? "") : ""
        ride.sourceFormat = ext
        ride.apply(parsed)
        ride.rider = bikes.defaultRider()
        ride.bike = target
        if let withoutDevice { ride.sportRawValue = withoutDevice.rawValue }
        ride.sourceFile = SourceFile(fileName: fileName, data: data)
        context.insert(ride)
        LibrarySave.save(context)
        // Several Bosch parts of one iPhone recording become one ride with its values (B-274), and Bosch
        // rides over a stretch of it one ride with its rest (B-406), whichever file comes last. A file
        // asked to be a ride of its own is not filled up.
        let parts = RecordingPartsService(env)
        if let merged = ride.source == .fit
            ? parts.joinParts(around: ride, filling: detectDuplicates, bikeGuessed: guessed)
            : parts.joinParts(of: ride, filling: detectDuplicates) {
            return ImportResult(fileName: fileName, outcome: .imported(rideID: merged.id))
        }
        // One Bosch ride over several recordings is split among them; the recordings get the Bosch values.
        // The new ride is gone afterwards (the Bosch ride is deleted, a recording is in the trash), so
        // what is needed of it is read before.
        let isBosch = ride.source == .fit
        if let pieces = isBosch ? parts.splitAcrossRecordings(ride) : parts.splitBoschRide(around: ride),
           let piece = pieces.first(where: { isBosch || $0.attachedSourceName == fileName }) ?? pieces.first {
            return ImportResult(fileName: fileName, outcome: .attached(rideID: piece.id))
        }
        return ImportResult(fileName: fileName, outcome: .imported(rideID: ride.id))
    }

    /// Refreshes an existing ride from a file on disk (security-scoped URLs allowed).
    func update(_ ride: Ride, withFileAt url: URL) throws(RideImportError) {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { throw .noRideData }
        try update(ride, with: data, fileName: url.lastPathComponent)
    }

    /// Refreshes an existing ride from a newer export. Keeps the local name (IMP-02).
    func update(_ ride: Ride, with data: Data, fileName: String) throws(RideImportError) {
        let ext = (fileName as NSString).pathExtension.lowercased()
        guard let importer = importers.first(where: { $0.fileExtensions.contains(ext) }) else {
            throw .noRideData
        }
        let parsed = try importer.parse(data)
        let incoming = RideSource(fileExtension: ext)

        // A GPX never replaces the Bosch values of a FIT ride (Requirements 3.3): it refreshes the
        // additional source.
        if incoming == .gpx, ride.source == .fit {
            attach(parsed, fileName: fileName, to: ride)
            if let merged = ride.mergedInto { merges.refresh(merged) }
            LibrarySave.save(context)
            return
        }

        let before = (samples: ride.samples, start: ride.startDate, fileName: ride.sourceFile?.fileName, source: ride.source)
        ride.apply(parsed)
        ride.sourceFormat = ext
        if let identifier = Self.parseFileName(fileName).sourceIdentifier { ride.sourceIdentifier = identifier }
        if incoming == .fit, before.source == .gpx {
            // The Bosch values replace the estimate; the GPX stays noted as an additional source and
            // its heart rate, temperature and motion values are kept.
            ride.attachedSourceName = before.fileName
            ride.attachedSourceFormat = RideSource.gpx.rawValue
            carrySensorValues(from: before.samples, startDate: before.start, to: ride)
        } else if incoming == .fit, ride.attachedSourceFormat != nil {
            carrySensorValues(from: before.samples, startDate: before.start, to: ride)
        } else if incoming == .gpx {
            ride.attachedSourceName = nil
            ride.attachedSourceFormat = nil
        }
        // A ride without a device keeps its kind (B-286); only one without either gets the default bike.
        if ride.bike == nil, ride.sportRawValue == nil { ride.bike = bikes.defaultBike() }
        if let file = ride.sourceFile {
            file.fileName = fileName
            file.data = data
        } else {
            ride.sourceFile = SourceFile(fileName: fileName, data: data)
        }
        if let merged = ride.mergedInto { merges.refresh(merged) }
        LibrarySave.save(context)
    }

    /// Re-parses rides whose stored parser version is older than the current one,
    /// from their archived original file. Local edits (name, trash) stay (NFR-17).
    /// Like the overview routes (R-30): only the outdated rides are fetched, parsing runs off the
    /// main actor in batches and each batch is saved, so a new parser version does not hang the app
    /// at launch and an interrupted run goes on where it stopped. Returns the number of updated rides.
    @discardableResult
    func reparseOutdatedRides(batchSize: Int = 20) async -> Int {
        var updated = 0
        var mergedToRefresh: Set<UUID> = []
        for importer in importers {
            let version = importer.parserVersion
            for format in importer.fileExtensions {
                let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
                    $0.sourceFormat == format && $0.parserVersion < version
                })
                let outdated = fetch(descriptor)
                for start in stride(from: 0, to: outdated.count, by: max(1, batchSize)) {
                    let batch = Array(outdated[start..<min(start + max(1, batchSize), outdated.count)])
                    let files = batch.map { $0.sourceFile?.data }
                    let parsed = await Task.detached(priority: .utility) {
                        files.map { data in data.flatMap { try? importer.parse($0) } }
                    }.value
                    // The ride may have been deleted or updated meanwhile.
                    for (ride, parsed) in zip(batch, parsed) where !ride.isDeleted && ride.parserVersion < version {
                        guard let parsed else { continue }
                        let before = ride.attachedSourceFormat == nil ? nil : (samples: ride.samples, start: ride.startDate)
                        ride.apply(parsed)
                        if let before { carrySensorValues(from: before.samples, startDate: before.start, to: ride) }
                        if ride.bike == nil, ride.sportRawValue == nil { ride.bike = bikes.defaultBike() }
                        if let merged = ride.mergedInto { mergedToRefresh.insert(merged.id) }
                        updated += 1
                    }
                    LibrarySave.save(context)
                }
            }
        }
        // A merged ride has no file of its own; it is rebuilt from its updated parts.
        for id in mergedToRefresh {
            if let ride = ride(withID: id) { merges.refresh(ride) }
        }
        if !mergedToRefresh.isEmpty { LibrarySave.save(context) }
        return updated
    }

    /// Computes the overview route (B-104) of every ride that has none or one from
    /// an older `OverviewRoute.version`, e.g. rides imported before v1.4. Decoding
    /// and simplifying run off the main actor in batches; each batch is saved, so
    /// an interrupted run goes on where it stopped. Returns the number of rides.
    @discardableResult
    func prepareOverviewRoutes(batchSize: Int = 20,
                                      progress: (_ done: Int, _ total: Int) -> Void = { _, _ in }) async -> Int {
        let version = OverviewRoute.version
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate { $0.overviewRouteVersion < version })
        let outdated = fetch(descriptor)
        guard !outdated.isEmpty else { return 0 }
        // Parts first: a merged ride is put together from its parts' routes.
        let single = outdated.filter { !$0.isMerged }
        let merged = outdated.filter(\.isMerged)
        var done = 0
        progress(0, outdated.count)
        for start in stride(from: 0, to: single.count, by: max(1, batchSize)) {
            let batch = Array(single[start..<min(start + max(1, batchSize), single.count)])
            let inputs = batch.map(\.samplesData)
            let routes = await Task.detached(priority: .utility) {
                inputs.map { data in TimeSeriesDamage.decode(data).map { OverviewRoute(samples: $0) } }
            }.value
            // The ride may have been deleted or updated meanwhile.
            for (ride, route) in zip(batch, routes) where !ride.isDeleted && ride.needsOverviewRoute {
                switch route {
                case .success(let route): ride.setOverviewRoute(route)
                // An unreadable time series keeps the stored route (B-268).
                case .failure(let error): TimeSeriesDamage.note(ride.id, error: error)
                }
            }
            LibrarySave.save(context)
            done += batch.count
            progress(done, outdated.count)
        }
        for ride in merged where !ride.isDeleted && ride.needsOverviewRoute { ride.updateOverviewRouteFromParts() }
        LibrarySave.save(context)
        progress(outdated.count, outdated.count)
        return outdated.count
    }

    /// Calculates the best minute (B-122) of every ride that has none or one from an older
    /// `PeakPower.version`, i.e. every ride imported before 1.7. Like the overview routes: decoding
    /// and calculating run off the main actor in batches, each batch is saved, so an interrupted
    /// run goes on where it stopped. Returns the number of rides.
    @discardableResult
    func preparePeakPower(batchSize: Int = 20,
                          progress: (_ done: Int, _ total: Int) -> Void = { _, _ in }) async -> Int {
        let version = PeakPower.version
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate { $0.peakPowerVersion < version })
        let outdated = fetch(descriptor)
        guard !outdated.isEmpty else { return 0 }
        // Parts first: a merged ride takes the best of its parts.
        let single = outdated.filter { !$0.isMerged }
        let merged = outdated.filter(\.isMerged)
        var done = 0
        progress(0, outdated.count)
        for start in stride(from: 0, to: single.count, by: max(1, batchSize)) {
            let batch = Array(single[start..<min(start + max(1, batchSize), single.count)])
            let inputs = batch.map(\.samplesData)
            let values = await Task.detached(priority: .utility) {
                inputs.map { data in TimeSeriesDamage.decode(data).map { PeakPower.bestAverage(of: $0) } }
            }.value
            // The ride may have been deleted or updated meanwhile.
            for (ride, value) in zip(batch, values) where !ride.isDeleted && ride.needsPeakPower {
                switch value {
                case .success(let value): ride.setPeakPower(value)
                // An unreadable time series keeps the stored value (B-268).
                case .failure(let error): TimeSeriesDamage.note(ride.id, error: error)
                }
            }
            LibrarySave.save(context)
            done += batch.count
            progress(done, outdated.count)
        }
        for ride in merged where !ride.isDeleted && ride.needsPeakPower { ride.updatePeakPowerFromParts() }
        LibrarySave.save(context)
        progress(outdated.count, outdated.count)
        return outdated.count
    }

    /// Calculates the figures of the track (curviness B-180, steepest climb and descent B-202) of every
    /// ride that has none or some from an older `TrackFigures.version`, i.e. every ride imported before. Like the best
    /// minute: decoding and calculating run off the main actor in batches, each batch is saved, so
    /// an interrupted run goes on where it stopped. A merged ride is calculated from its own
    /// samples; the analysis ends a run at the seam. Returns the number of rides.
    @discardableResult
    func prepareTrackFigures(batchSize: Int = 20,
                          progress: (_ done: Int, _ total: Int) -> Void = { _, _ in }) async -> Int {
        let version = TrackFigures.version
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate { $0.trackFiguresVersion < version })
        let outdated = fetch(descriptor)
        guard !outdated.isEmpty else { return 0 }
        var done = 0
        progress(0, outdated.count)
        for start in stride(from: 0, to: outdated.count, by: max(1, batchSize)) {
            let batch = Array(outdated[start..<min(start + max(1, batchSize), outdated.count)])
            let inputs = batch.map(\.samplesData)
            let values = await Task.detached(priority: .utility) {
                inputs.map { data in TimeSeriesDamage.decode(data).map { TrackFigures(samples: $0) } }
            }.value
            // The ride may have been deleted or updated meanwhile.
            for (ride, value) in zip(batch, values) where !ride.isDeleted && ride.needsTrackFigures {
                switch value {
                case .success(let value): ride.setTrackFigures(value)
                // An unreadable time series keeps the stored values (B-268).
                case .failure(let error): TimeSeriesDamage.note(ride.id, error: error)
                }
            }
            LibrarySave.save(context)
            done += batch.count
            progress(done, outdated.count)
        }
        progress(outdated.count, outdated.count)
        return outdated.count
    }

    /// Imports the anonymized sample ride (V-05) under the given name and marks it
    /// as a sample. If one is already there, it is returned (and restored from the trash).
    @discardableResult
    func importSample(data: Data, name: String) -> Ride? {
        if let existing = RideService(env).sampleRides().first {
            existing.deletedAt = nil
            LibrarySave.save(context)
            return existing
        }
        let result = importFile(data: data, fileName: "SampleRide.fit")
        guard case .imported(let id) = result.outcome, let ride = ride(withID: id) else { return nil }
        ride.isSample = true
        ride.name = name
        LibrarySave.save(context)
        return ride
    }

    /// The ride `parsed` is already in the library as; throws when the library cannot be read.
    private func findDuplicate(sourceIdentifier: String?, parsed: ParsedRide) throws -> Ride? {
        if let sourceIdentifier {
            var descriptor = FetchDescriptor<Ride>(predicate: #Predicate { $0.sourceIdentifier == sourceIdentifier })
            descriptor.fetchLimit = 1
            if let match = try fetchOrThrow(descriptor).first { return match }
        }
        let from = parsed.startDate.addingTimeInterval(-1)
        let to = parsed.startDate.addingTimeInterval(1)
        let distance = parsed.summary.distance
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate { $0.startDate >= from && $0.startDate <= to })
        return try fetchOrThrow(descriptor).first { abs($0.distance - distance) < 1 }
    }

    /// Splits a Bosch export name like "Reinheim Rundfahrt-5e1f0c2a-7b3d-4c8e-9a61-2f4d8b0c3e57.fit"
    /// into the ride title and the Bosch ride UUID (IMP-03).
    nonisolated static func parseFileName(_ fileName: String) -> (title: String, sourceIdentifier: String?) {
        let base = (fileName as NSString).deletingPathExtension
        let pattern = /^(.*?)-([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})$/
        if let match = base.wholeMatch(of: pattern) {
            let title = String(match.1).trimmingCharacters(in: .whitespaces)
            return (title.isEmpty ? base : title, String(match.2).lowercased())
        }
        return (base, nil)
    }
    /// How far the start times of two files of one ride may be apart, in seconds.
    static let similarStartTolerance: TimeInterval = 60
    /// Two files of one ride whose starts lie further apart still match if they overlap for at least
    /// this share of the shorter one (B-232): Bosch Flow and the iPhone are started and stopped by
    /// hand, on 3.11.2026 98 s apart at the start and 200 s at the end.
    static let similarOverlapShare = 0.8
    /// How far back a ride may have started to overlap a new one, in seconds; longer rides are rare.
    static let similarLookBack: TimeInterval = 12 * 3600
    /// How far the GPS paths may be apart, as a share of the longer one.
    static let similarDistanceTolerance = 0.10

    /// The ride of `bike` that `parsed` records again, if there is one. Rides of other bikes never
    /// match: two people on one tour start together and ride the same route (group ride), and
    /// their files are different rides. Rides in the trash, the sample ride and rides that are
    /// part of a merged ride do not match. The closest start wins.
    func findSimilarRide(to parsed: ParsedRide, bike: Bike?, onlyCycling: Bool = false) -> Ride? {
        let newEnd = parsed.startDate.addingTimeInterval(parsed.summary.elapsedTime)
        let from = parsed.startDate.addingTimeInterval(-Self.similarLookBack)
        let to = max(parsed.startDate.addingTimeInterval(Self.similarStartTolerance), newEnd)
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && !$0.isSample && $0.deletedAt == nil
        })
        let candidates = fetch(descriptor)
            .filter { $0.mergedInto == nil && !$0.isMerged }
            .filter { bike == nil || $0.bike == nil || $0.bike?.id == bike?.id }
            .filter { !onlyCycling || $0.sport == .cycling }
            .filter {
                abs($0.startDate.timeIntervalSince(parsed.startDate)) <= Self.similarStartTolerance
                    || Self.overlapShare(start: $0.startDate, duration: $0.elapsedTime,
                                         start: parsed.startDate, duration: parsed.summary.elapsedTime) >= Self.similarOverlapShare
            }
            .sorted { abs($0.startDate.timeIntervalSince(parsed.startDate)) < abs($1.startDate.timeIntervalSince(parsed.startDate)) }
        guard !candidates.isEmpty else { return nil }

        let newPath = GPSPath.length(of: parsed.samples)
        guard newPath > 0 else { return nil }
        let newRoute = OverviewRoute(samples: parsed.samples)
        for ride in candidates {
            let samples = ride.samples
            let path = GPSPath.length(of: samples)
            guard path > 0, abs(path - newPath) <= Self.similarDistanceTolerance * max(path, newPath) else { continue }
            let route = ride.overviewRoute.flatMap { $0.isEmpty ? nil : $0 } ?? OverviewRoute(samples: samples)
            if RouteMatch.matches(route, newRoute) { return ride }
        }
        return nil
    }

    /// The open device of the newest ride with this drive-unit serial number (B-329); `nil` for an
    /// unknown number, or when that device is archived or not a bicycle.
    func bikeOfSerial(_ serial: UInt64?) -> Bike? {
        guard let serial else { return nil }
        let number = Int64(truncatingIfNeeded: serial)
        var descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.deviceSerialNumber == number && $0.deletedAt == nil && !$0.isSample
        }, sortBy: [SortDescriptor(\.startDate, order: .reverse)])
        descriptor.fetchLimit = 20
        let found = fetch(descriptor).lazy.compactMap(\.bike).first
        guard let found, !found.isArchived, found.kind.sport == .cycling else { return nil }
        return found
    }

    /// The share of the shorter of two time spans that both cover; 0 if one has no length.
    static func overlapShare(start a: Date, duration da: TimeInterval, start b: Date, duration db: TimeInterval) -> Double {
        let shorter = min(da, db)
        guard shorter > 0 else { return 0 }
        let overlap = min(a.addingTimeInterval(da), b.addingTimeInterval(db)).timeIntervalSince(max(a, b))
        return max(0, overlap) / shorter
    }

    /// Adds the extra source of a GPX file to a Bosch ride: its heart rate, temperature and motion
    /// values go into the time series, the file is noted. The Bosch values stay (Requirements 3.3).
    func attach(_ parsed: ParsedRide, fileName: String, to ride: Ride) {
        carrySensorValues(from: parsed.samples, startDate: parsed.startDate, to: ride)
        ride.attachedSourceName = fileName
        ride.attachedSourceFormat = RideSource.gpx.rawValue
    }

    /// Copies heart rate and temperature from `source` (a time series starting at `startDate`) to the
    /// nearest sample of the ride, if that is within `sensorTolerance` seconds.
    func carrySensorValues(from source: [RideSample], startDate: Date, to ride: Ride) {
        var samples = ride.samples
        guard !samples.isEmpty else { return }
        // Seconds the source axis runs ahead of the ride's.
        let shift = startDate.timeIntervalSince(ride.startDate)
        let heartRates = source.compactMap { s in s.heartRate.map { (time: s.time + shift, value: Double($0)) } }
        let temperatures = source.compactMap { s in s.temperature.map { (time: s.time + shift, value: $0) } }
        // The motion values of an iPhone recording (B-245, B-248): a Bosch file has none, so without
        // carrying them over a FIT for the same ride would wipe lean, acceleration and road surface.
        let leans = source.compactMap { s in s.lean.map { (time: s.time + shift, value: $0) } }
        let accelerations = source.compactMap { s in s.acceleration.map { (time: s.time + shift, value: $0) } }
        let roughness = source.compactMap { s in s.roughness.map { (time: s.time + shift, value: $0) } }
        guard !heartRates.isEmpty || !temperatures.isEmpty || !leans.isEmpty || !accelerations.isEmpty
                || !roughness.isEmpty else { return }
        let order = samples.indices.sorted { samples[$0].time < samples[$1].time }
        Self.assign(heartRates, to: order, in: &samples) { $0.heartRate = Int($1.rounded()) }
        Self.assign(temperatures, to: order, in: &samples) { $0.temperature = $1 }
        Self.assign(leans, to: order, in: &samples) { $0.lean = $1 }
        Self.assign(accelerations, to: order, in: &samples) { $0.acceleration = $1 }
        Self.assign(roughness, to: order, in: &samples) { $0.roughness = $1 }
        ride.setSamples(samples)
    }

    /// How far apart in seconds two samples may be to count as the same moment.
    static let sensorTolerance: TimeInterval = 5

    private static func assign(_ values: [(time: TimeInterval, value: Double)], to order: [Int], in samples: inout [RideSample],
                               set: (inout RideSample, Double) -> Void) {
        guard !values.isEmpty else { return }
        let sorted = values.sorted { $0.time < $1.time }
        var j = 0
        for index in order {
            let t = samples[index].time
            while j + 1 < sorted.count, abs(sorted[j + 1].time - t) <= abs(sorted[j].time - t) { j += 1 }
            if abs(sorted[j].time - t) <= sensorTolerance { set(&samples[index], sorted[j].value) }
        }
    }
    /// The facts of a file for the duplicate dialog; `nil` if no importer reads it.
    func facts(ofFileAt url: URL) -> DuplicateFacts? {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let ext = url.pathExtension.lowercased()
        guard let data = try? Data(contentsOf: url),
              let importer = importers.first(where: { $0.fileExtensions.contains(ext) }),
              let parsed = try? importer.parse(data) else { return nil }
        return DuplicateFacts(parsed: parsed, source: RideSource(fileExtension: ext))
    }
}
