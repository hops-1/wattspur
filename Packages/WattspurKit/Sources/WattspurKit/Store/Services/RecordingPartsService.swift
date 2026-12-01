import Foundation
import SwiftData

/// Several Bosch rides inside one iPhone recording (B-274). Bosch Flow saves a tour with long pauses
/// as several rides, the iPhone as one recording with pauses. A Bosch file matches a ride only with
/// about the same distance (`ImportService.findSimilarRide`), so the parts stayed apart from the
/// recording. Now: when the Bosch rides that lie wholly inside a recording add up to its distance, they
/// are merged (as with "Merge Rides"), take the recording's name, bike, heart rate, lean angle,
/// acceleration and roughness, and the recording goes to the trash, where it can be restored.
/// The opposite, one Bosch ride over several recordings, is split (`splitAcrossRecordings`). Bosch
/// rides that cover only a stretch of a recording become one ride with the rest of it (B-406).
struct RecordingPartsService: LibraryService {
    let env: LibraryEnvironment
    init(_ env: LibraryEnvironment) { self.env = env }

    /// How far a part may start before or end after the recording: the Bosch clock and the moment the
    /// rider taps "Start" differ by a little.
    static let spanTolerance: TimeInterval = 120
    /// The Bosch distances together against the GPS path of the recording. The wheel sensor counts
    /// about 5 % more than the GPS (`ImportService`); a missing short part or a long one too many
    /// falls outside.
    static let distanceShare = 0.9...1.2
    /// A stretch of a recording that no Bosch ride covers counts as ridden from this distance on, in
    /// metres; less is the moment between the two "Start" taps (B-406).
    static let restDistance = 200.0

    /// After a Bosch ride came in (or came again): if it belongs to a recording together with other
    /// Bosch rides, merges them and returns the merged ride; else `nil` and nothing changes. A part of a
    /// merged ride stands for that ride.
    /// `bikeGuessed`: the bike of `ride` is only a guess of the import (B-329), so it does not keep
    /// the ride from a bicycle recording on another bike (B-406).
    @discardableResult
    func joinParts(around ride: Ride, filling: Bool = true, bikeGuessed: Bool = false) -> Ride? {
        let ride = ride.mergedInto ?? ride
        guard Self.isBosch(ride), ride.deletedAt == nil, !ride.isSample else { return nil }
        let guess = bikeGuessed ? ride.id : nil
        if let recording = recording(containing: ride) {
            return joinParts(of: recording, filling: filling, guessed: guess)
        }
        return filling ? rest(containing: ride).flatMap { fillRest($0, guessed: guess) } : nil
    }

    /// The Bosch rides inside `recording`, merged with its values, if they add up to its distance.
    /// Bosch rides merged before (by hand, or two parts of three) count as one piece of it. If they
    /// cover only a stretch of it and `filling` is on, the rest of the recording joins them (B-406).
    @discardableResult
    func joinParts(of recording: Ride, filling: Bool = true, guessed: UUID? = nil) -> Ride? {
        joinCompleteParts(of: recording) ?? (filling ? fill(recording, guessed: guessed) : nil)
    }

    private func joinCompleteParts(of recording: Ride) -> Ride? {
        let pieces = boschRides(inside: recording)
        let parts = pieces.flatMap { $0.isMerged ? $0.sortedParts : [$0] }
        guard parts.count >= 2 else { return nil }
        let samples = recording.samples
        let path = GPSPath.length(of: samples)
        let sum = pieces.reduce(0) { $0 + $1.distance }
        guard path > 0, Self.distanceShare.contains(sum / path) else { return nil }
        // Overlapping parts (one tour exported twice) cannot be merged: ask before writing anything,
        // else the parts keep an attached GPX that is not there (S-34).
        let merges = MergeService(env)
        guard merges.mergeProblem(pieces) == nil else { return nil }

        for part in parts { take(from: recording, into: part, fileName: recording.sourceFile?.fileName) }
        guard let merged = try? merges.merge(pieces, name: recording.name) else { return nil }
        if let bike = recording.bike { merged.bike = bike }
        RideService(env).moveToTrash(recording)
        LibrarySave.save(context)
        return merged
    }

    /// Gives a Bosch part what only the recording has: heart rate, motion values and the bike.
    private func take(from recording: Ride, into part: Ride, fileName: String?) {
        ImportService(env).carrySensorValues(from: recording.samples, startDate: recording.startDate, to: part)
        part.attachedSourceName = fileName
        part.attachedSourceFormat = RideSource.gpx.rawValue
        if let bike = recording.bike { part.bike = bike }
    }

    // MARK: Bosch rides over a stretch of a recording (B-406)

    /// What a recording and the Bosch rides inside it give together.
    private struct Filling {
        /// The Bosch rides as they are in the library, and the single rides behind them.
        var pieces: [Ride]
        var parts: [Ride]
        /// The stretches no Bosch ride covers, as new rides that are not in the library yet.
        var rests: [Ride]
    }

    /// After Bosch Flow stopped before the iPhone did (1.12.2026: ten minutes earlier), the Bosch ride
    /// and the recording stayed apart and the ride counted twice. Now they become one ride: the Bosch
    /// values for its stretch, the recording's for the rest. The recording goes to the trash.
    private func fill(_ recording: Ride, guessed: UUID?) -> Ride? {
        guard let filling = filling(of: recording, guessed: guessed), !filling.rests.isEmpty else { return nil }
        // Bosch rides that make up the whole distance are another case (`joinCompleteParts`).
        let path = GPSPath.length(of: recording.samples)
        let sum = filling.pieces.reduce(0) { $0 + $1.distance }
        guard sum / path < Self.distanceShare.lowerBound, !Self.overlap(filling.parts + filling.rests) else { return nil }

        for part in filling.parts { take(from: recording, into: part, fileName: recording.sourceFile?.fileName) }
        for rest in filling.rests { context.insert(rest) }
        guard let merged = try? MergeService(env).merge(filling.pieces + filling.rests, name: recording.name) else { return nil }
        if let bike = recording.bike { merged.bike = bike }
        RideService(env).moveToTrash(recording)
        LibrarySave.save(context)
        return merged
    }

    /// A later Bosch ride over a rest of a joined recording takes its place; what it leaves uncovered
    /// stays as a smaller rest. Returns the joined ride.
    private func fillRest(_ rest: Ride, guessed: UUID?) -> Ride? {
        guard let merged = rest.mergedInto, let filling = filling(of: rest, guessed: guessed) else { return nil }
        let share = filling.pieces.reduce(0) { $0 + $1.distance } / GPSPath.length(of: rest.samples)
        let others = merged.sortedParts.filter { $0.id != rest.id }
        let added = filling.parts + filling.rests
        guard !filling.rests.isEmpty || Self.distanceShare.contains(share), !Self.overlap(others + added) else { return nil }

        let fileName = others.first { $0.source == .fit }?.attachedSourceName ?? rest.sourceFile?.fileName
        for part in filling.parts { take(from: rest, into: part, fileName: fileName) }
        for new in filling.rests { context.insert(new) }
        // A Bosch ride merged before is dissolved into its parts.
        for piece in filling.pieces where piece.isMerged {
            piece.parts = []
            context.delete(piece)
        }
        rest.mergedInto = nil
        for part in added { part.mergedInto = merged }
        merged.parts = others + added
        MergeService(env).refresh(merged)
        RideService(env).moveToTrash(rest)
        LibrarySave.save(context)
        return merged
    }

    /// The Bosch rides inside `recording` that follow its line, and what is left of it; `nil` if
    /// there is none. `guessed` names a Bosch ride whose bike does not count. Nothing is written.
    private func filling(of recording: Ride, guessed: UUID?) -> Filling? {
        guard recording.source == .gpx, recording.attachedSourceFormat == nil, !recording.isMerged,
              recording.deletedAt == nil, !recording.isSample else { return nil }
        let samples = recording.samples
        let pieces = boschRides(inside: recording).filter { piece in
            // Another bike is another rider on the same tour (group ride, B-104).
            let sameBike = piece.bike == nil || recording.bike == nil || piece.bike?.id == recording.bike?.id
            guard piece.mergedInto == nil, sameBike || piece.id == guessed && recording.sport == .cycling
            else { return false }
            return Self.parts(of: piece).allSatisfy { Self.follows($0, samples, from: recording.startDate) }
        }
        guard !pieces.isEmpty else { return nil }
        let parts = pieces.flatMap(Self.parts(of:)).sorted { $0.startDate < $1.startDate }
        guard !Self.overlap(parts) else { return nil }

        // The gaps between the Bosch rides, by their start and elapsed time as `RideMerge` sees them.
        var rests: [Ride] = []
        var from = Date.distantPast
        for index in 0...parts.count {
            let to = index < parts.count ? min(parts[index].startDate, Self.span(of: parts[index]).lowerBound) : .distantFuture
            let stretch = samples.filter {
                let date = recording.startDate.addingTimeInterval($0.time)
                return date > from && date < to
            }
            if let rest = restRide(stretch, of: recording, number: rests.count + 1) { rests.append(rest) }
            guard index < parts.count else { break }
            let part = parts[index]
            from = max(part.startDate.addingTimeInterval(part.elapsedTime), Self.span(of: part).upperBound)
        }
        return Filling(pieces: pieces, parts: parts, rests: rests)
    }

    /// A stretch of a recording as a ride of its own, with its own GPX file, so reading the file
    /// again (NFR-17) gives the stretch and not the whole recording; `nil` if it is too short.
    private func restRide(_ stretch: [RideSample], of recording: Ride, number: Int) -> Ride? {
        guard stretch.count >= 2, let importer = env.importers.first(where: { $0.fileExtensions.contains("gpx") })
        else { return nil }
        let data = GPXWriter.document(name: recording.name,
                                      segments: [GPXWriter.Segment(startDate: recording.startDate, samples: stretch)],
                                      creator: GPXWriter.iPhoneCreator, bikeID: recording.bike?.id,
                                      sport: recording.sport, kind: recording.sportRawValue.flatMap(BikeKind.init(rawValue:)))
        guard let parsed = try? importer.parse(data), parsed.summary.distance >= Self.restDistance else { return nil }
        let ride = Ride(name: recording.name, startDate: parsed.startDate)
        ride.sourceFormat = RideSource.gpx.rawValue
        ride.apply(parsed)
        // Heart rate and temperature are not in the file just written.
        ImportService(env).carrySensorValues(from: recording.samples, startDate: recording.startDate, to: ride)
        ride.timeZoneIdentifier = recording.timeZoneIdentifier
        ride.rider = recording.rider
        ride.bike = recording.bike
        ride.sportRawValue = recording.sportRawValue
        let base = ((recording.sourceFile?.fileName ?? recording.name) as NSString).deletingPathExtension
        ride.sourceFile = SourceFile(fileName: "\(base) (\(number + 1)).gpx", data: data)
        return ride
    }

    /// `true` if the Bosch ride runs along what the recording has for its time: about the same
    /// distance on the GPS and the same line (as `ImportService.findSimilarRide`).
    private static func follows(_ part: Ride, _ recording: [RideSample], from start: Date) -> Bool {
        let span = span(of: part)
        let cut = recording.filter { span.contains(start.addingTimeInterval($0.time)) }
        let samples = part.samples
        let cutPath = GPSPath.length(of: cut), path = GPSPath.length(of: samples)
        guard cutPath > 0, path > 0,
              abs(cutPath - path) <= ImportService.similarDistanceTolerance * max(cutPath, path) else { return false }
        return RouteMatch.matches(OverviewRoute(samples: cut), OverviewRoute(samples: samples))
    }

    private static func parts(of ride: Ride) -> [Ride] {
        ride.isMerged ? ride.sortedParts : [ride]
    }

    /// As `MergeService.mergeProblem` decides it, also for rides not in the library yet.
    private static func overlap(_ rides: [Ride]) -> Bool {
        RideMerge.overlaps(rides.map {
            RideMerge.Part(startDate: $0.startDate, summary: $0.summary, samples: [], workKilojoules: 0)
        })
    }

    /// The rest of a joined recording whose time covers the ride's: a recording that is a part of a
    /// merged ride beside Bosch rides.
    private func rest(containing ride: Ride) -> Ride? {
        let span = Self.span(of: ride)
        let from = span.lowerBound.addingTimeInterval(-ImportService.similarLookBack)
        let to = span.lowerBound.addingTimeInterval(Self.spanTolerance)
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && $0.deletedAt == nil && !$0.isSample
        })
        return fetch(descriptor).first { candidate in
            guard candidate.source == .gpx, candidate.attachedSourceFormat == nil, !candidate.isMerged,
                  let merged = candidate.mergedInto, merged.deletedAt == nil,
                  merged.sortedParts.contains(where: { $0.source == .fit }),
                  Self.mayEnd(candidate, after: span.upperBound) else { return false }
            let window = Self.window(of: candidate)
            return window.contains(span.lowerBound) && window.contains(span.upperBound)
        }
    }

    // MARK: One Bosch ride over several recordings

    /// After a Bosch ride came in (or came again): if it covers several iPhone recordings, splits it
    /// into one Bosch ride per recording and returns them, oldest first; else `nil` and nothing
    /// changes. The opposite of `joinParts`: on 11.11.2026 Bosch Flow saved the way to work and the way
    /// home as one ride, the iPhone as two recordings, and the three stayed apart. Each piece takes the
    /// Bosch values of its time, the recording's name, bike, heart rate and lean angle; the recordings
    /// go to the trash, where they can be restored. The whole Bosch ride goes to the trash too (S-37);
    /// it gives its Bosch ID to the pieces, so the file imported again finds a piece and does not bring
    /// the whole ride back. A name changed by hand on it goes to every piece.
    @discardableResult
    func splitAcrossRecordings(_ ride: Ride) -> [Ride]? {
        guard ride.source == .fit, !ride.isMerged, ride.mergedInto == nil, ride.attachedSourceFormat == nil,
              ride.deletedAt == nil, !ride.isSample else { return nil }
        let recordings = recordings(inside: ride)
        guard recordings.count >= 2 else { return nil }
        let path = recordings.reduce(0) { $0 + GPSPath.length(of: $1.samples) }
        guard path > 0, Self.distanceShare.contains(ride.distance / path) else { return nil }

        let samples = ride.samples
        let pieces = recordings.map { recording in
            let window = Self.window(of: recording)
            return samples.filter { window.contains(ride.startDate.addingTimeInterval($0.time)) }
        }
        guard pieces.allSatisfy({ $0.count >= 2 }) else { return nil }
        let total = samples.count

        let imports = ImportService(env)
        let editedName = Self.nameEditedByHand(ride) ? ride.name : nil
        var rides: [Ride] = []
        for (recording, piece) in zip(recordings, pieces) {
            let parsed = Self.parsed(piece, of: ride, share: Double(piece.count) / Double(total))
            let part = Ride(name: editedName ?? recording.name, startDate: parsed.startDate)
            part.sourceIdentifier = ride.sourceIdentifier
            part.sourceFormat = ride.sourceFormat
            part.apply(parsed)
            part.rider = ride.rider
            part.bike = recording.bike ?? ride.bike
            if let file = ride.sourceFile, let data = file.data {
                part.sourceFile = SourceFile(fileName: file.fileName, data: data)
            }
            context.insert(part)
            imports.carrySensorValues(from: recording.samples, startDate: recording.startDate, to: part)
            part.attachedSourceName = recording.sourceFile?.fileName
            part.attachedSourceFormat = RideSource.gpx.rawValue
            rides.append(part)
        }
        ride.sourceIdentifier = ""
        RideService(env).moveToTrash(recordings + [ride])
        LibrarySave.save(context)
        return rides
    }

    /// `true` if the ride's name is not the one the import gave it: the title in the Bosch file name.
    static func nameEditedByHand(_ ride: Ride) -> Bool {
        guard let fileName = ride.sourceFile?.fileName else { return false }
        let name = ride.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !name.isEmpty && name != ImportService.parseFileName(fileName).title
    }

    /// After a recording came in: if a Bosch ride covers it and other recordings, splits that ride
    /// (`splitAcrossRecordings`); else `nil`.
    @discardableResult
    func splitBoschRide(around recording: Ride) -> [Ride]? {
        guard recording.source == .gpx, recording.attachedSourceFormat == nil, !recording.isMerged,
              recording.mergedInto == nil, recording.deletedAt == nil, !recording.isSample else { return nil }
        let span = Self.span(of: recording)
        let from = span.lowerBound.addingTimeInterval(-ImportService.similarLookBack)
        let to = span.lowerBound.addingTimeInterval(Self.spanTolerance)
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && $0.deletedAt == nil && !$0.isSample
        })
        let covering = fetch(descriptor).first { candidate in
            guard candidate.source == .fit, candidate.attachedSourceFormat == nil,
                  candidate.mergedInto == nil, !candidate.isMerged,
                  Self.mayEnd(candidate, after: span.upperBound) else { return false }
            let window = Self.window(of: candidate)
            return window.contains(span.lowerBound) && window.contains(span.upperBound)
        }
        return covering.flatMap(splitAcrossRecordings)
    }

    /// The recordings on their own (no Bosch file attached, not merged) whose points lie wholly inside
    /// the Bosch ride's time, oldest first.
    private func recordings(inside ride: Ride) -> [Ride] {
        let window = Self.window(of: ride)
        let from = window.lowerBound
        let to = window.upperBound
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && $0.deletedAt == nil && !$0.isSample
        }, sortBy: [SortDescriptor(\.startDate)])
        return fetch(descriptor).filter { candidate in
            guard candidate.id != ride.id, candidate.source == .gpx, candidate.attachedSourceFormat == nil,
                  candidate.mergedInto == nil, !candidate.isMerged, Self.mayEnd(candidate, before: to) else { return false }
            let span = Self.span(of: candidate)
            return window.contains(span.lowerBound) && window.contains(span.upperBound)
        }
    }

    /// One piece of a Bosch ride as a ride of its own: its points from zero, its distance from the wheel
    /// sensor where the points have it, else its `share` of the ride's.
    static func parsed(_ piece: [RideSample], of ride: Ride, share: Double) -> ParsedRide {
        let first = piece[0].time
        let base = piece.first { $0.distance != nil }?.distance
        let samples = piece.map { sample in
            var sample = sample
            sample.time -= first
            if let base, let distance = sample.distance { sample.distance = distance - base }
            return sample
        }
        var summary = FITRideImporter.summary(estimatedFrom: samples)
        if base == nil || summary.distance <= 0 {
            summary.distance = ride.distance * share
            summary.averageSpeed = summary.timerTime > 0 ? summary.distance / summary.timerTime : nil
        }
        let powers = samples.compactMap(\.power)
        return ParsedRide(startDate: ride.startDate.addingTimeInterval(first), summary: summary, samples: samples,
                          deviceSerialNumber: ride.deviceSerialNumber.map { UInt64(bitPattern: $0) },
                          parserVersion: ride.parserVersion,
                          workKilojoules: powers.isEmpty ? nil : powers.reduce(0.0) { $0 + Double($1) } / 1000)
    }

    /// A Bosch ride on its own, or a merged ride made of Bosch rides only.
    private static func isBosch(_ ride: Ride) -> Bool {
        guard ride.mergedInto == nil else { return false }
        if ride.isMerged { return ride.sortedParts.allSatisfy { $0.source == .fit } }
        return ride.source == .fit
    }

    /// When the ride really ran: from its first to its last point. The start in a Bosch file can lie
    /// long before the first point (7.11.2026: start 11:00, first point 12:14), and the elapsed time
    /// counts from there; without points, the start and the elapsed time.
    static func span(of ride: Ride) -> ClosedRange<Date> {
        let samples = ride.samples
        guard let first = samples.first?.time, let last = samples.last?.time, last >= first else {
            return ride.startDate...ride.startDate.addingTimeInterval(max(ride.elapsedTime, 0))
        }
        return ride.startDate.addingTimeInterval(first)...ride.startDate.addingTimeInterval(last)
    }

    /// A GPX ride on its own (no Bosch file attached, not merged) whose time covers the ride's.
    private func recording(containing ride: Ride) -> Ride? {
        let span = Self.span(of: ride)
        let from = span.lowerBound.addingTimeInterval(-ImportService.similarLookBack)
        let to = span.lowerBound.addingTimeInterval(Self.spanTolerance)
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && $0.deletedAt == nil && !$0.isSample
        })
        return fetch(descriptor).first { candidate in
            guard candidate.source == .gpx, candidate.attachedSourceFormat == nil,
                  candidate.mergedInto == nil, !candidate.isMerged,
                  Self.mayEnd(candidate, after: span.upperBound) else { return false }
            let window = Self.window(of: candidate)
            return window.contains(span.lowerBound) && window.contains(span.upperBound)
        }
    }

    /// Cheap checks with the stored start and elapsed time, before the time series is read (S-35).
    /// The last point lies at the start plus the elapsed time or before; without an elapsed time every
    /// ride may fit.
    private static func mayEnd(_ ride: Ride, after date: Date) -> Bool {
        ride.elapsedTime <= 0 || ride.startDate.addingTimeInterval(ride.elapsedTime + spanTolerance) >= date
    }

    /// For a GPX ride only: its elapsed time ends at its last point (`GPXRideImporter`). A Bosch
    /// elapsed time may run on after the last point.
    private static func mayEnd(_ ride: Ride, before date: Date) -> Bool {
        ride.elapsedTime <= 0 || ride.startDate.addingTimeInterval(ride.elapsedTime) <= date.addingTimeInterval(spanTolerance)
    }

    /// The recording's time with the tolerance on both sides.
    private static func window(of recording: Ride) -> ClosedRange<Date> {
        let span = span(of: recording)
        return span.lowerBound.addingTimeInterval(-spanTolerance)...span.upperBound.addingTimeInterval(spanTolerance)
    }

    /// The Bosch rides (and merged Bosch rides) whose points lie wholly inside the recording's time,
    /// oldest first. A Bosch start may lie hours before its first point, so the search reaches back.
    private func boschRides(inside recording: Ride) -> [Ride] {
        let window = Self.window(of: recording)
        let from = window.lowerBound.addingTimeInterval(-ImportService.similarLookBack)
        let to = window.upperBound
        let descriptor = FetchDescriptor<Ride>(predicate: #Predicate {
            $0.startDate >= from && $0.startDate <= to && $0.deletedAt == nil && !$0.isSample
        }, sortBy: [SortDescriptor(\.startDate)])
        return fetch(descriptor).filter { ride in
            guard ride.id != recording.id, Self.isBosch(ride), Self.mayEnd(ride, after: window.lowerBound)
            else { return false }
            let span = Self.span(of: ride)
            return window.contains(span.lowerBound) && window.contains(span.upperBound)
        }
    }
}
